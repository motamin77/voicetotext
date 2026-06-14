$token = "eyJhbGciOiJIUzI1NiJ9.eyJzeXN0ZW0iOiJzYWhhYiIsImNyZWF0ZVRpbWUiOiIxNDA1MDMyMTEzNTExMzc1MSIsInVuaXF1ZUZpZWxkcyI6eyJ1c2VybmFtZSI6ImI0NWFlOTNjLTkxMTUtNDU5YS04OTM3LTM4YTI2M2MyM2NhZiJ9LCJncm91cE5hbWUiOiJkZTE0YzlmM2Y2MjQ2YmEzODcwYzMxYTM3NzQ0ODgyYyIsImRhdGEiOnsic2VydmljZUlEIjoiNGVkNzY5ZTYtNDgxNC00ZGNiLWEzZWQtZTU1ZWI5Y2FiZjhlIiwicmFuZG9tVGV4dCI6Im5VVjlnIn19.WjQ9AfJZNfs_vvvZVuTa_kvsEPd09pJFnXEDhnf6V_A"

$headers = @{
    "gateway-token" = $token
    "accept" = "application/json"
}

$audioPath = "C:\Users\asus\Desktop\test.mp3"

if (Test-Path $audioPath) {
    Write-Host "Audio file found: $audioPath"
} else {
    Write-Host "Audio file NOT found: $audioPath"
    Write-Host "Using a dummy file for testing connectivity..."
    $audioPath = $null
}

try {
    Write-Host "Sending request to API..."
    Write-Host "URL: https://partai.gw.isahab.ir/avanegar/v2/avanegar/request"
    
    if ($audioPath -and (Test-Path $audioPath)) {
        $response = Invoke-WebRequest -Uri "https://partai.gw.isahab.ir/avanegar/v2/avanegar/request" -Method POST -Headers $headers -InFile $audioPath -TimeoutSec 60
    } else {
        $response = Invoke-WebRequest -Uri "https://partai.gw.isahab.ir/avanegar/v2/avanegar/request" -Method POST -Headers $headers -TimeoutSec 60
    }
    
    Write-Host "Status: " $response.StatusCode
    Write-Host "Content: " $response.Content
} catch {
    Write-Host "ERROR: " $_.Exception.Message
    if ($_.Exception.Response) {
        Write-Host "Status Code: " $_.Exception.Response.StatusCode.value__
        Write-Host "Response: " $_.Exception.Response.GetResponseStreamReader().ReadToEnd()
    }
}