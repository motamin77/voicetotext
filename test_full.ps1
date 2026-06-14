$token = "eyJhbGciOiJIUzI1NiJ9.eyJzeXN0ZW0iOiJzYWhhYiIsImNyZWF0ZVRpbWUiOiIxNDA1MDMyMTEzNTExMzc1MSIsInVuaXF1ZUZpZWxkcyI6eyJ1c2VybmFtZSI6ImI0NWFlOTNjLTkxMTUtNDU5YS04OTM3LTM4YTI2M2MyM2NhZiJ9LCJncm91cE5hbWUiOiJkZTE0YzlmM2Y2MjQ2YmEzODcwYzMxYTM3NzQ0ODgyYyIsImRhdGEiOnsic2VydmljZUlEIjoiNGVkNzY5ZTYtNDgxNC00ZGNiLWEzZWQtZTU1ZWI5Y2FiZjhlIiwicmFuZG9tVGV4dCI6Im5VVjlnIn19.WjQ9AfJZNfs_vvvZVuTa_kvsEPd09pJFnXEDhnf6V_A"

$url = "https://partai.gw.isahab.ir/avanegar/v2/avanegar/request"

Write-Host "=== API Test with User-Agent ===" -ForegroundColor Cyan
Write-Host "URL: $url"

$filePath = "C:\Users\asus\Desktop\test.mp3"

if (-not (Test-Path $filePath)) {
    $mp3Header = [byte[]](0xFF,0xFB,0x90,0x44,0x00,0x00,0x01,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00)
    [System.IO.File]::WriteAllBytes($filePath, $mp3Header)
}

Write-Host "File: $filePath" -ForegroundColor Green

try {
    $request = [System.Net.HttpWebRequest]::Create($url)
    $request.Method = "POST"
    $request.Timeout = 60000
    $request.Accept = "application/json"
    $request.Headers.Add("gateway-token", $token)
    
    # Add Cloudflare-bypassing headers
    $request.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36"
    $request.Referer = "https://partai.gw.isahab.ir/"
    $request.Host = "partai.gw.isahab.ir"
    
    $fileBytes = [System.IO.File]::ReadAllBytes($filePath)
    $fileName = [System.IO.Path]::GetFileName($filePath)
    
    $memStream = New-Object System.IO.MemoryStream
    $bw = New-Object System.IO.BinaryWriter($memStream)
    
    function WriteLine($str) {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($str + "`r`n")
        $bw.Write($bytes)
    }
    
    $boundary = "--" + [System.Guid]::NewGuid().ToString()
    
    function WriteField($name, $value) {
        WriteLine $boundary
        WriteLine "Content-Disposition: form-data; name=`"$name`""
        WriteLine ""
        WriteLine $value
    }
    
    WriteField "model" "default"
    WriteField "srt" "false"
    WriteField "inverseNormalizer" "false"
    WriteField "timestamp" "false"
    WriteField "spokenPunctuation" "false"
    WriteField "punctuation" "false"
    WriteField "numSpeakers" "0"
    WriteField "diarize" "false"
    WriteField "hotwords[]" ""
    
    WriteLine $boundary
    WriteLine "Content-Disposition: form-data; name=`"audio`"; filename=`"$fileName`""
    WriteLine "Content-Type: audio/mpeg"
    WriteLine ""
    
    $preFileBytes = $memStream.ToArray()
    $totalLength = $preFileBytes.Length + $fileBytes.Length + 4
    $request.ContentLength = $totalLength
    
    $stream = $request.GetRequestStream()
    $stream.Write($preFileBytes, 0, $preFileBytes.Length)
    $stream.Write($fileBytes, 0, $fileBytes.Length)
    $stream.Write([System.Text.Encoding]::UTF8.GetBytes("`r`n--`r`n"), 0, 4)
    $stream.Close()
    
    Write-Host "Request sent with browser-like headers..." -ForegroundColor Yellow
    
    try {
        $response = $request.GetResponse()
        $reader = New-Object System.IO.StreamReader $response.GetResponseStream()
        $result = $reader.ReadToEnd()
        
        Write-Host "`n=== SUCCESS Response ===" -ForegroundColor Green
        Write-Host "Status: $($response.StatusCode)"
        Write-Host "Content: $result"
        $response.Close()
    } catch [System.Net.WebException] {
        $webEx = [System.Net.WebException]$_.Exception
        $errResp = $webEx.Response
        if ($errResp) {
            $reader = New-Object System.IO.StreamReader $errResp.GetResponseStream()
            $errorContent = $reader.ReadToEnd()
            
            Write-Host "`n=== ERROR Response ===" -ForegroundColor Red
            Write-Host "HTTP Status: $([int]$webEx.Response.StatusCode) $($webEx.Response.StatusDescription)"
            
            if ($errorContent.Length -gt 500) {
                Write-Host "Error (truncated): $($errorContent.Substring(0, 500))..."
            } else {
                Write-Host "Error Content: $errorContent"
            }
        }
    }
} catch {
    Write-Host "Exception: $($_.Exception.Message)" -ForegroundColor Red
}