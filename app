import streamlit as st
import yfinance as yf
import pandas as pd
import plotly.graph_objects as go
from datetime import datetime

# הגדרות כותרת
st.set_page_config(page_title="Stock Vision AI", layout="wide")
st.title("📈 מערכת לניתוח וחיזוי השקעות")

# סרגל צד לבחירת מניה
ticker = st.sidebar.text_input("הכנס סימול מניה (למשל: AAPL, TSLA):", "MSFT")
period = st.sidebar.selectbox("טווח זמן לניתוח:", ["1mo", "3mo", "6mo", "1y", "2y", "5y"])

# משיכת נתונים
@st.cache_data(ttl=60) # עדכון נתונים כל דקה
def load_data(symbol, p):
    data = yf.download(symbol, period=p, interval="1d")
    return data

data = load_data(ticker, period)

if not data.empty:
    # חישוב אינדיקטורים בסיסיים לחיזוי
    data['MA20'] = data['Close'].rolling(window=20).mean()
    data['MA50'] = data['Close'].rolling(window=50).mean()
    
    # תצוגת מחיר נוכחי
    last_price = data['Close'].iloc[-1]
    st.metric(label=f"מחיר נוכחי ({ticker})", value=f"${last_price:.2f}")

    # גרף אינטראקטיבי
    fig = go.Figure()
    fig.add_trace(go.Candlestick(x=data.index, open=data['Open'], high=data['High'], 
                                 low=data['Low'], close=data['Close'], name='מחיר שוק'))
    fig.add_trace(go.Scatter(x=data.index, y=data['MA20'], line=dict(color='orange'), name='ממוצע 20 יום'))
    fig.update_layout(title=f"גרף מניית {ticker}", xaxis_rangeslider_visible=False)
    st.plotly_chart(fig, use_container_width=True)

    # לוגיקת "חיזוי" פשוטה
    st.subheader("🤖 ניתוח וחיזוי")
    if data['MA20'].iloc[-1] > data['MA50'].iloc[-1]:
        st.success("מגמה חיובית: הממוצע הקצר מעל הארוך (סיגנל קנייה פוטנציאלי).")
    else:
        st.warning("מגמה שלילית: הממוצע הקצר מתחת לארוך (זהירות נדרשת).")

else:
    st.error("לא נמצאו נתונים עבור הסימול שהוזן.")
