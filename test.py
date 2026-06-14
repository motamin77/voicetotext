import requests

url = "https://partai.gw.isahab.ir/avanegar/v2/avanegar/request"
headers = {
    "gateway-token": "eyJhbGciOiJIUzI1NiJ9.eyJzeXN0ZW0iOiJzYWhhYiIsImNyZWF0ZVRpbWUiOiIxNDA1MDMyMTEzNTExMzc1MSIsInVuaXF1ZUZpZWxkcyI6eyJ1c2VybmFtZSI6ImI0NWFlOTNjLTkxMTUtNDU5YS04OTM3LTM4YTI2M2MyM2NhZiJ9LCJncm91cE5hbWUiOiJkZTE0YzlmM2Y2MjQ2YmEzODcwYzMxYTM3NzQ0ODgyYyIsImRhdGEiOnsic2VydmljZUlEIjoiNGVkNzY5ZTYtNDgxNC00ZGNiLWEzZWQtZTU1ZWI5Y2FiZjhlIiwicmFuZG9tVGV4dCI6Im5VVjlnIn19.WjQ9AfJZNfs_vvvZVuTa_kvsEPd09pJFnXEDhnf6V_A",
    "accept": "application/json"
}
files = {
    "audio": ("voice.mp3", open("voice.mp3", "rb"), "audio/mpeg")
}
data = {
    "model": "default",
    "punctuation": "false",
    "timestamp": "false",
    "diarize": "false",
    "hotwords[]": "سلام,خداحافظ"
}

response = requests.post(url, headers=headers, files=files, data=data)
print("وضعیت:", response.status_code)
print("پاسخ:", response.json())