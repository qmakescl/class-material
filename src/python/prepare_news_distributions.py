"""「뉴스로 읽는 네 분포」 자료 페이지용 수능 표준점수 도수분포를 만든다.

입력: datasets/suneung/2026-standard-score-distribution.xlsx
      교육부·한국교육과정평가원이 2025-12-04 보도자료에 붙인 「영역/과목별 표준점수 도수분포」
      https://www.korea.kr/briefing/pressReleaseView.do?newsId=156733221
출력: docs/assets/data/suneung-2026.js            (window.SUNEUNG26, 위젯용)
      docs/downlodable/수능-2026-표준점수.csv       (실습용, UTF-8 BOM)

국어·수학의 표준점수별 인원(계)만 쓴다. 성별 열은 쓰지 않는다.

실행: uv run python src/python/prepare_news_distributions.py
"""

from __future__ import annotations

import csv
import json
from pathlib import Path

from openpyxl import load_workbook

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "datasets" / "suneung" / "2026-standard-score-distribution.xlsx"
OUT_JS = ROOT / "docs" / "assets" / "data" / "suneung-2026.js"
OUT_CSV = ROOT / "docs" / "downlodable" / "수능-2026-표준점수.csv"

# 시트 '국수'에서 영역 이름 → 표준점수 열의 위치(계는 그 오른쪽 세 번째 열)
COLUMNS = {"국어": 0, "수학": 5}


def read_scores() -> dict[str, list[tuple[int, int]]]:
    """영역마다 (표준점수, 인원)을 점수 오름차순으로 돌려준다."""
    sheet = load_workbook(SRC, data_only=True)["국수"]
    result: dict[str, list[tuple[int, int]]] = {}
    for name, col in COLUMNS.items():
        rows, running, total = [], 0, None
        for row in sheet.iter_rows(min_row=8, values_only=True):
            if isinstance(row[col], (int, float)):
                running += row[col + 3]
                # 원표의 누적 열과 맞는지 행마다 확인한다
                assert running == row[col + 4], (name, row[col])
                rows.append((int(row[col]), int(row[col + 3])))
            elif row[col] == "계":
                total = row[col + 3]
        assert total == running, (name, total, running)
        result[name] = sorted(rows)
    return result


def main() -> None:
    scores = read_scores()
    payload = {
        "source": "한국교육과정평가원, 2026학년도 수능 영역/과목별 표준점수 도수분포(2025-12-04)",
        "kor": scores["국어"],
        "math": scores["수학"],
    }
    OUT_JS.write_text(
        "/* 생성 파일 — 직접 수정하지 않는다.\n"
        "   src/python/prepare_news_distributions.py 가 datasets/suneung/ 에서 만든다. [표준점수, 인원] */\n"
        f"window.SUNEUNG26 = {json.dumps(payload, ensure_ascii=False, separators=(',', ':'))};\n",
        encoding="utf-8",
    )
    with OUT_CSV.open("w", encoding="utf-8-sig", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["영역", "표준점수", "인원"])
        for name, rows in scores.items():
            writer.writerows((name, s, n) for s, n in rows)
    for name, rows in scores.items():
        n = sum(c for _, c in rows)
        mean = sum(s * c for s, c in rows) / n
        sd = (sum((s - mean) ** 2 * c for s, c in rows) / n) ** 0.5
        print(f"{name}: {len(rows)}개 점수, {n:,}명, 평균 {mean:.2f}, 표준편차 {sd:.2f}")


if __name__ == "__main__":
    main()
