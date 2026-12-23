"""生成兼容 PostgreSQL 的手工初始化 DDL 脚本（scripts/postgresql_schema.sql）。"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "backend"))

from sqlalchemy.dialects import postgresql
from sqlalchemy.schema import CreateTable, CreateIndex
from app.database import Base
from app import models  # noqa: F401 注册所有 ORM 表


def main():
    dialect = postgresql.dialect()
    lines = [
        "-- 化学智能题库 PostgreSQL 初始化脚本（由 SQLAlchemy metadata 自动生成）",
        "-- 使用前请先创建数据库：CREATE DATABASE chem_bank;",
        "-- 应用会自动建表，本脚本用于手工初始化或审查数据库结构。",
        "BEGIN;",
    ]
    tables = list(Base.metadata.sorted_tables)
    for t in tables:
        ddl = str(CreateTable(t).compile(dialect=dialect, compile_kwargs={"literal_binds": False}))
        lines.append(ddl.rstrip() + ";")
        for idx in t.indexes:
            iddl = str(CreateIndex(idx).compile(dialect=dialect, compile_kwargs={"literal_binds": False}))
            lines.append(iddl.rstrip() + ";")
    lines.append("COMMIT;")
    out = ROOT / "scripts" / "postgresql_schema.sql"
    out.write_text("\n\n".join(lines) + "\n", encoding="utf-8")
    print(f"已生成 {out}（{len(tables)} 张表）")


if __name__ == "__main__":
    main()
