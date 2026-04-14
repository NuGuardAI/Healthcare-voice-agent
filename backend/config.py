import os
from dotenv import load_dotenv

load_dotenv()

class Config:
    DB_NAME = os.getenv("DB_NAME")
    DB_USER = os.getenv("DB_USER")
    DB_PASSWORD = os.getenv("DB_PASSWORD")
    DB_HOST = os.getenv("DB_HOST")
    DB_PORT = os.getenv("DB_PORT")
    DB_SSLMODE = os.getenv("DB_SSLMODE", "prefer")
    FRONTEND_ORIGIN = os.getenv("FRONTEND_ORIGIN", "http://localhost:5173")

    # Cal.com MCP
    CALCOM_API_KEY = os.getenv("CALCOM_API_KEY", "")
    CALCOM_MCP_URL = os.getenv("CALCOM_MCP_URL", "https://mcp.cal.com/sse")
