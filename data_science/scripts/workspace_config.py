"""Shared local workspace configuration for PASA data science."""

import os
from pathlib import Path

DEFAULT_WORKSPACE = (
    Path(__file__).resolve().parents[1]
    / "datasets"
    / "workspace"
)

BASE_DIR = Path(
    os.environ.get("PASA_DATA_DIR", str(DEFAULT_WORKSPACE))
).expanduser().resolve()

BASE_DIR.mkdir(parents=True, exist_ok=True)