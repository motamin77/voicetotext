import streamlit as st
import requests
import os

# ---------------- تنظیمات API ----------------
API_URL = "https://partai.gw.isahab.ir/avanegar/v2/avanegar/request"
# توصیه می‌شود توکن را از متغیر محیطی بخوانید
DEFAULT_TOKEN = os.getenv("GATEWAY_TOKEN", "eyJhbGciOiJIUzI1NiJ9.eyJzeXN0ZW0iOiJzYWhhYiIsImNyZWF0ZVRpbWUiOiIxNDA1MDMyMTEzNTExMzc1MSIsInVuaXF1ZUZpZWxkcyI6eyJ1c2VybmFtZSI6ImI0NWFlOTNjLTkxMTUtNDU5YS04OTM3LTM4YTI2M2MyM2NhZiJ9LCJncm91cE5hbWUiOiJkZTE0YzlmM2Y2MjQ2YmEzODcwYzMxYTM3NzQ0ODgyYyIsImRhdGEiOnsic2VydmljZUlEIjoiNGVkNzY5ZTYtNDgxNC00ZGNiLWEzZWQtZTU1ZWI5Y2FiZjhlIiwicmFuZG9tVGV4dCI6Im5VVjlnIn19.WjQ9AfJZNfs_vvvZVuTa_kvsEPd09pJFnXEDhnf6V_A")

# ---------------- تنظیمات صفحه ----------------
st.set_page_config(page_title="🎙️ تبدیل صوت به متن", page_icon="🎙️", layout="wide")
st.title("🎙️ تبدیل صوت به متن هوشمند")
st.markdown("فایل MP3 خود را آپلود کنید، تنظیمات را اعمال کنید و متن استخراج‌شده را ببینید.")

# ---------------- سایدبار: تنظیمات ----------------
with st.sidebar:
    st.header("⚙️ تنظیمات تبدیل")
    punctuation = st.toggle("افزودن علائم نگارشی", value=False)
    timestamp = st.toggle("همراه با زمان‌بندی", value=False)
    diarize = st.toggle("تشخیص گوینده", value=False)
    hotwords = st.text_input("کلمات کلیدی (با ویرگول جدا کنید)", value="سلام,خداحافظ")
    
    st.markdown("---")
    token = st.text_input("🔑 Gateway Token", value=DEFAULT_TOKEN, type="password", help="توکن احراز هویت سرویس")
    st.caption("💡 امنیت: هرگز توکن را در کدهای عمومی (گیت‌هاب) قرار ندهید.")

# ---------------- بخش اصلی ----------------
uploaded_file = st.file_uploader("📁 فایل صوتی (MP3/WAV) را اینجا بکشید یا انتخاب کنید", type=["mp3", "wav", "ogg"])

if uploaded_file is not None:
    st.success(f"✅ فایل با موفقیت بارگذاری شد: `{uploaded_file.name}` ({uploaded_file.size / 1024:.1f} KB)")
    
    if st.button("🔄 شروع تبدیل به متن", type="primary", use_container_width=True):
        with st.spinner("⏳ در حال پردازش صوت... لطفاً صبر کنید."):
            try:
                # 1. آماده‌سازی فایل و داده‌ها
                files = {
                    "audio": (uploaded_file.name, uploaded_file, "audio/mpeg")
                }
                data = {
                    "model": "default",
                    "punctuation": str(punctuation).lower(),
                    "timestamp": str(timestamp).lower(),
                    "diarize": str(diarize).lower(),
                    "hotwords[]": hotwords
                }
                headers = {
                    "gateway-token": token,
                    "accept": "application/json"
                }

                # 2. ارسال درخواست به API
                response = requests.post(API_URL, headers=headers, files=files, data=data, timeout=60)
                response.raise_for_status()
                result = response.json()

                # 3. استخراج متن (سازگار با ساختارهای مختلف JSON)
                output_text = (
                    result.get("text", "") or 
                    result.get("result", {}).get("text", "") or 
                    result.get("data", {}).get("text", "") or 
                    str(result)
                )
                status = result.get("status", "موفقیت‌آمیز")

                # 4. نمایش نتیجه
                st.success(f"🎉 تبدیل با موفقیت انجام شد. وضعیت: `{status}`")
                st.divider()
                st.subheader("📝 متن استخراج‌شده:")
                st.text_area("پاسخ نهایی", value=output_text, height=250, key="output_text")
                
                # نمایش داده‌های تکمیلی در صورت وجود
                st.divider()
                st.subheader("📊 داده‌های تکمیلی API:")
                st.json(result)

            except requests.exceptions.HTTPError as e:
                st.error(f"❌ خطای HTTP: {e}")
                st.code(response.text, language="json")
            except requests.exceptions.ConnectionError:
                st.error("🌐 خطا در اتصال به اینترنت یا سرور API. لطفاً اتصال خود را بررسی کنید.")
            except requests.exceptions.Timeout:
                st.error("⏱️ زمان پاسخ‌دهی API به پایان رسید. لطفاً فایل حجیم‌تر را فشرده کنید یا بعداً重试 کنید.")
            except Exception as e:
                st.error(f"🚨 یک خطای غیرمنتظره رخ داد: `{str(e)}`")
else:
    st.info("⬆️ لطفاً ابتدا یک فایل صوتی آپلود کنید تا دکمه تبدیل فعال شود.")

# ---------------- فوتر ----------------
st.divider()
st.caption("ساخته شده با 🐍 Streamlit + 🌐 Requests | API سرویس اوانگار")