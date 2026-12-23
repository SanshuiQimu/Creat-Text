"""数据库初始化脚本：创建全部表结构并幂等导入原创示例题库。

用法（项目根目录执行）：
    python scripts/init_db.py
若需指向 PostgreSQL，请在根目录 .env 或环境变量中设置 DATABASE_URL。
"""
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "backend"))
os.chdir(ROOT / "backend")

from app.config import DATABASE_URL  # noqa: E402
from app.database import Base, engine, SessionLocal  # noqa: E402
from app.services.seed_data import seed_all, build_seed_questions  # noqa: E402


def main():
    print(f"[init_db] 数据库连接: {DATABASE_URL.split('@')[-1] if '@' in DATABASE_URL else DATABASE_URL}")
    Base.metadata.create_all(bind=engine)
    db = SessionLocal()
    try:
        seed_all(db)
    finally:
        db.close()
    print("[init_db] 表结构与种子数据就绪（幂等：重复执行不会重复插入题目或知识点）。")


if __name__ == "__main__":
    main()
