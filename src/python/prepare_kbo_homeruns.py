"""2025 KBO 타석 기록에서 이항분포·포아송분포 자료 페이지용 홈런 데이터를 만든다.

출력: docs/assets/data/kbo-homeruns.js  (window.KBO_HR)

담는 내용
- dist    : 경기당 홈런 수(두 팀 합)별 경기 수.
- slices  : 경기를 타석 순서로 n등분했을 때 홈런이 하나라도 나온 칸 수의 경기당 평균.
            칸이 "있다/없다"만 말할 수 있으면 같은 칸의 두 번째 홈런부터 잃어버린다.
- games   : 칸 나누기를 보여 줄 실제 경기(타석 수와 홈런이 나온 타석의 순서).
- byHome  : 홈 팀별 경기 수와 경기당 평균 홈런. 경기마다 λ가 같지 않다는 것을 보인다.

실행: uv run python src/python/prepare_kbo_homeruns.py
"""

from __future__ import annotations

import json
import sqlite3
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DB = ROOT / "datasets" / "kbo_dashboard.sqlite3"
OUT = ROOT / "docs" / "assets" / "data" / "kbo-homeruns.js"

# 네이버 팀 코드 → 2025 시즌 팀 이름
TEAMS = {"KT": "KT", "LG": "LG", "HT": "KIA", "SK": "SSG", "SS": "삼성",
         "HH": "한화", "LT": "롯데", "NC": "NC", "WO": "키움", "OB": "두산"}
SLICES = (3, 6, 9, 18, 36)


def lit_cells(pa: int, hr: list[int], n: int) -> int:
    """타석 pa개를 n등분했을 때 홈런이 하나라도 든 칸의 수."""
    return len({i * n // pa for i in hr})


def main() -> None:
    con = sqlite3.connect(DB)
    games: dict[str, list] = defaultdict(list)
    sql = ("select game_pk, game_date, home_team, away_team, inning, events from plate_appearances "
           "where events is not null and events <> '' order by game_date, game_pk, at_bat_number")
    for pk, date, home, away, inning, event in con.execute(sql):
        games[pk].append((date, home, away, inning, event))
    con.close()

    records = []
    for pk, rows in games.items():
        date, home, away, *_ = rows[0]
        records.append({"pk": pk, "date": date[:10], "home": TEAMS[home], "away": TEAMS[away], "pa": len(rows),
                        "innings": max(r[3] for r in rows), "hr": [i for i, r in enumerate(rows) if r[4] == "home_run"]})

    n_games = len(records)
    total_pa = sum(r["pa"] for r in records)
    counts = [len(r["hr"]) for r in records]
    total_hr = sum(counts)
    mean = total_hr / n_games
    var = sum((c - mean) ** 2 for c in counts) / n_games
    c = Counter(counts)
    dist = [c[k] for k in range(max(counts) + 1)]

    slices = [{"n": n, "lit": round(sum(lit_cells(r["pa"], r["hr"], n) for r in records) / n_games, 3)} for n in SLICES]

    by_home = defaultdict(list)
    for r in records:
        by_home[r["home"]].append(len(r["hr"]))
    home = sorted(({"team": t, "games": len(v), "mean": round(sum(v) / len(v), 2)} for t, v in by_home.items()),
                  key=lambda d: d["mean"])
    between = sum(len(v) * (sum(v) / len(v) - mean) ** 2 for v in by_home.values()) / n_games

    # 예시 경기: 9이닝 경기 가운데 홈런 수가 2, 4, 6, 9인 첫 경기. 4개 이상은 9등분에서 겹치는 경기만 쓴다.
    picks = []
    for k in (2, 4, 6, 9):
        for r in records:
            if len(r["hr"]) == k and r["innings"] == 9 and (k < 4 or lit_cells(r["pa"], r["hr"], 9) < k):
                picks.append({key: r[key] for key in ("date", "home", "away", "pa", "hr")})
                break

    data = {"source": "2025 KBO (slothman3878/kbo_playbyplay, CC BY 4.0)", "games": n_games, "pa": total_pa, "hr": total_hr,
            "mean": round(mean, 4), "var": round(var, 4), "dist": dist, "slices": slices, "byHome": home,
            "betweenHomeVar": round(between, 4), "examples": picks}
    OUT.write_text("/* 생성 파일 — 직접 수정하지 않는다.\n   src/python/prepare_kbo_homeruns.py 가 datasets/kbo_dashboard.sqlite3 에서 만든다. */\n"
                   f"window.KBO_HR = {json.dumps(data, ensure_ascii=False, separators=(',', ':'))};\n", encoding="utf-8")
    print(OUT.relative_to(ROOT), json.dumps(data, ensure_ascii=False, indent=1))


if __name__ == "__main__":
    main()
