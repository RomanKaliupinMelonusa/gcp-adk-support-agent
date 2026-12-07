"""Shared pytest setup.

Loads the project's .env before any test imports the agent, the same way
app/fast_api_app.py does for the server. Without it, tests that import
app.agent directly have no GOOGLE_CLOUD_PROJECT and the model client falls
back to asking for an API key. Variables already in the environment (CI)
win over .env.
"""

from pathlib import Path

from dotenv import load_dotenv

load_dotenv(Path(__file__).resolve().parents[1] / ".env")
