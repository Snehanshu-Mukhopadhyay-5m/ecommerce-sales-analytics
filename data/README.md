# Dataset Reproduction Guide

Raw and processed data files are excluded from version control via `.gitignore` to keep the repository lightweight.

## Source
* **Dataset:** Brazilian E-Commerce Public Dataset by Olist (Kaggle)
* **URL:** https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
* **Scope:** ~100,000 real marketplace orders (2016–2018) across 9 relational CSV tables.

## Local Setup
Download all 9 CSV files into `data/raw/` using KaggleHub:

```bash
python -c "import kagglehub, shutil; from pathlib import Path; src = Path(kagglehub.dataset_download('olistbr/brazilian-ecommerce')); dst = Path('data/raw'); dst.mkdir(parents=True, exist_ok=True); [shutil.copy2(f, dst / f.name) for f in src.glob('*.csv')]"