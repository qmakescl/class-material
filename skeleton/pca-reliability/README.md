# pca-reliability: 주성분 분석과 신뢰도 실습 폴더

[여러 문항을 하나의 점수로 - 주성분 분석과 신뢰도](https://qmakescl.github.io/class-material/statistics/pca-reliability.html)
자료의 08절 "프롬프트로 따라 하기"를 하기 위한 작업 폴더의 뼈대다. 폴더 구조와 코딩 에이전트가 따를 규칙
(`AGENTS.md`)이 미리 들어 있다. **자료 파일은 들어 있지 않으므로** 아래 안내대로 각자 넣는다.
이 폴더를 VS Code로 **폴더째** 열고, 자료에 실린 프롬프트를 코딩 에이전트에 차례로 붙여 넣는다.

## 폴더 구조

```text
pca-reliability/
├── AGENTS.md             # 코딩 에이전트가 따를 규칙 (자료 보호, R, 그림, 한글, 보고서)
├── CLAUDE.md             # Claude Code용: AGENTS.md를 불러온다
├── scripts/              # R 스크립트 (처음엔 비어 있다)
├── dataset/
│   ├── raw/              # 원본. 손대지 않는다
│   │   └── knhanes/      # 국민건강영양조사 hn24_all.sas7bdat 를 각자 넣는다
│   └── working/          # 정리한 분석용 파일 (kn_*.rds)
└── output/               # 표(CSV), 그림(PNG), 보고서(.md)
```

- 스크립트 안의 경로는 이 폴더(`pca-reliability/`)를 기준으로 적는다. VS Code에서 폴더를 열면
  R 터미널의 작업 폴더가 여기가 되어 `dataset/raw/knhanes/hn24_all.sas7bdat` 같은 상대 경로가 그대로 통한다.
- `scripts/`, `dataset/working/`, `output/`의 `.gitkeep`은 빈 폴더를 유지하려고 둔 빈 파일이다. 지워도 된다.

## 각자 준비할 자료

| 자료 | 내용 | 준비 |
| --- | --- | --- |
| `dataset/raw/knhanes/hn24_all.sas7bdat` | 국민건강영양조사 2024 기본 DB. 우울(PHQ-9)과 불안(GAD-7)의 문항별 응답을 쓴다 | 각자 신청해 내려받는다 ([안내](dataset/raw/knhanes/README.md)). 범주형 자료의 실습 폴더 `categorical-tests`에 이미 받아 두었으면 같은 파일을 복사해 넣는다 |
| (R 패키지 psych) `bfi` | 성격검사 응답. 부가의 역문항 항목에서 친화성 5문항을 쓴다 | 패키지에 들어 있다 |

## 실습의 순서

| 단계 | 하는 일 | 남는 파일 |
| --- | --- | --- |
| 데이터 처리 | 쓸 열만 읽고 19세 이상, 16문항 모두 응답한 사람을 고른다 | `scripts/rel01_prepare.R`, `dataset/working/kn_phq_gad.rds`, `output/rel01_flow.csv` |
| 필수 | 문항의 상관, 주성분 분석, 크론바흐 알파 | `scripts/rel02_analysis.R`, `output/rel02_*.csv` |
| 부가 | 평행분석, 요인분석과 오메가, 다분상관, 역문항, 스크리 그림 가운데 골라 더한다 | `rel02_analysis.R`에 이어서, `output/rel02_*.csv`, `output/rel02_scree.png` |
| 보고서 | 저장된 표만 읽고 결과 문단과 표를 쓴다 | `output/rel02_report.md` |

## 필요한 것

- R과 VS Code, R 확장. 설치는 [VS Code에서 R 실행하기](https://qmakescl.github.io/class-material/data-science/VScode-R-languageserver.html)를 따른다.
- R 패키지: tidyverse, haven, psych. 부가는 GPArotation(요인 회전), showtext(그림의 한글)도 쓴다.
  showtext는 Noto Sans KR 글꼴을 내려받으므로 처음 한 번은 인터넷이 필요하다.

## 이 폴더를 자기 저장소로 관리할 때

`.gitignore`가 국민건강영양조사 원시자료(`dataset/raw/knhanes/`)와 그 가공본(`dataset/working/kn_*.rds`)을
커밋하지 않게 막는다. 이 자료는 이용 조건상 다시 나눠 줄 수 없으므로 이 설정을 지우지 않는다.

이 실습의 점수는 선별용이며 진단이 아니다. 힘든 마음이 이어지면 자살예방 상담전화 109에서 24시간 도움을 받을 수 있다.

자료: [Q의 데이터 이야기 자료](https://qmakescl.github.io/class-material/) · CC BY-SA 4.0
