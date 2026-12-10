/* 자료 목록의 단일 원본. 새 자료를 발행하면 이 배열 끝에 한 항목을 추가한다.
   홈(최근 3개)과 과목별 목록 페이지(전체, 최신순)가 모두 이 목록을 읽는다.
   - subject: statistics | data-science | ai | things | life
   - href: docs/ 기준 상대 경로 (예: "statistics/foo.html")
   - tags: 과목 1개 + 유형 1개 + 주제 2~5개 (DESIGN.md "태그" 참고)
   - date: 발행일 YYYY-MM-DD (같은 날짜면 배열에서 뒤쪽이 더 최신)
   - practice: true 이면 카드에 '실습 포함' 배지를 단다 (선택)
   - parts: 여러 편을 한 카드로 묶을 때 편마다 { label, title, href }를 적는다 (선택).
     카드 전체 링크 대신 편마다 링크가 그려진다. href에는 첫 편을 적어 둔다. */
window.MATERIALS = [
  {
    subject: "statistics",
    label: "인터랙티브 실습",
    title: "확률에 대하여",
    description: "표본공간과 사건, 조건부확률과 베이즈, 확률변수와 분포, 표집분포와 추론, 다중검정까지 시뮬레이션으로 확인합니다.",
    href: "statistics/grad-probability-lab.html",
    tags: ["통계", "시뮬레이션", "확률", "조건부확률", "베이즈정리", "확률분포"],
    date: "2026-09-12"
  },
  {
    subject: "statistics",
    label: "인터랙티브 실습",
    title: "점추정과 신뢰구간",
    description: "추정량과 추정치, 좋은 추정량의 성질, 95% 신뢰구간의 의미를 표본 추출 시뮬레이션으로 확인합니다.",
    href: "statistics/point-estimation-confidence-interval.html",
    tags: ["통계", "시뮬레이션", "점추정", "신뢰구간", "표본오차"],
    date: "2026-09-18"
  },
  {
    subject: "statistics",
    label: "인터랙티브 실습",
    title: "통계적 가설검정",
    description: "모평균에 대한 검정을 예로 가설, 유의수준, 검정력, p값과 가설검정 절차를 시뮬레이션으로 확인합니다.",
    href: "statistics/hypothesis-testing.html",
    tags: ["통계", "시뮬레이션", "가설검정", "유의수준", "검정력", "p값", "효과크기"],
    date: "2026-09-18"
  },
  {
    subject: "statistics",
    label: "인터랙티브 실습",
    title: "회귀분석 조금 깊이 보기 - 최소제곱과 잔차",
    description: "엑셀 추세선에서 출발해 잔차와 제곱합, R², 잔차 진단까지 단순 선형회귀를 직접 조작하며 확인합니다.",
    href: "statistics/least-squares-residuals.html",
    tags: ["통계", "시각화", "회귀분석", "최소제곱", "잔차", "결정계수"],
    date: "2026-09-21"
  },
  {
    subject: "statistics",
    label: "인터랙티브 실습",
    title: "t 분포와 자유도",
    description: "자유도가 2, 8, 16, 32로 커질 때 t 분포가 표준정규분포에 가까워지는 모습을 겹쳐 확인합니다.",
    href: "statistics/t-distribution-degrees-of-freedom.html",
    tags: ["통계", "시각화", "t분포", "자유도", "표본분포"],
    date: "2026-09-21"
  },
  {
    subject: "ai",
    label: "인공지능 작동이해",
    title: "LLM은 무엇을 배우고, 배운 것을 어떻게 쓰나",
    description: "대규모 언어 모델이 사전학습부터 배포까지 무엇을 배우고, 그 배운 것을 답으로 어떻게 만들어 내는지 단계별 체험과 예시로 확인합니다.",
    href: "ai/llm-what-it-learns.html",
    tags: ["인공지능", "개념정리", "LLM", "사전학습", "파라미터", "토큰"],
    date: "2026-09-25"
  },
  {
    subject: "ai",
    label: "인공지능 작동이해",
    title: "코딩 에이전트는 어떻게 일하나",
    description: "코딩 에이전트를 모델(LLM)과 그것을 감싸는 하네스로 나누어, 글만 쓰는 모델이 도구 호출과 반복으로 실제 작업을 해내는 구조를 단계별 체험과 예시로 확인합니다.",
    href: "ai/coding-agent-how-it-works.html",
    tags: ["인공지능", "개념정리", "코딩에이전트", "하네스", "LLM", "도구호출", "컨텍스트창"],
    date: "2026-09-26"
  },
  {
    subject: "ai",
    label: "MNIST 예제",
    title: "흉부 X선 28×28로 배우는 딥러닝",
    description: "28×28 흉부 X선(PneumoniaMNIST)으로 데이터, 전처리, 모델, 손실, 학습, 평가까지 딥러닝의 전 과정을 단계별로 체험합니다.",
    href: "ai/pneumoniamnist-deep-learning.html",
    tags: ["인공지능", "시각화", "딥러닝", "이미지분류", "손실함수", "모델평가"],
    date: "2026-09-26"
  },
  {
    subject: "ai",
    label: "인터랙티브 실습",
    title: "회귀에서 딥러닝으로 - 직선 하나가 신경망이 되기까지",
    description: "회귀직선을 뉴런 하나로 다시 읽고, 경사하강법·은닉층·소프트맥스를 거쳐 MNIST 분류기까지 실측 자료로 직접 움직여 봅니다.",
    href: "ai/regression-to-deep-learning.html",
    practice: true,
    tags: ["인공지능", "시뮬레이션", "딥러닝", "회귀분석", "경사하강법", "손실함수", "신경망"],
    date: "2026-09-30"
  },
  {
    subject: "data-science",
    label: "인터랙티브 실습",
    title: "지리학과 졸업생의 평균 연봉이 가장 높았다!",
    description: "평균 연봉 1위 이야기를 실제 정부 통계에 조던을 넣어 다시 계산하며, 평균을 읽을 때 먼저 물어볼 것을 확인합니다.",
    href: "data-science/geography-graduate-salary-outlier.html",
    tags: ["데이터과학", "사례분석", "평균", "이상치", "통계해석"],
    date: "2026-09-26"
  },
  {
    subject: "data-science",
    label: "개념 정리",
    title: "데이터로 세상을 읽을 때 조심할 것들",
    description: "평균으로의 회귀, 표집 편향, 심슨의 역설 — 숫자는 맞는데 결론이 틀리는 상황들을 2025년 KBO 실측 기록을 살펴보며, 데이터로 세상 읽기와 깊이 살펴보기로 나누어 확인합니다.",
    href: "data-science/analysis-traps-three-paradoxes.html",
    tags: ["데이터과학", "개념정리", "통계해석", "표본오차", "평균으로의회귀", "심슨의역설", "선택편향"],
    date: "2026-09-30"
  },
  {
    subject: "data-science",
    label: "R·Python 실습",
    title: "R과 Python 을 이용해 세상읽기",
    description: "비 오는 날 지하철 승객은 줄어들까? 2025년 서울 지하철 승하차 인원과 기상청 관측 자료를 찾고, 읽고, 다듬고, 요약하는 과정을 여섯 장과 과제로 나누어 R과 Python으로 나란히 따라 합니다.",
    href: "data-science/readtheworld/index.html",
    practice: true,
    tags: ["데이터과학", "사례분석", "R", "Python", "공공데이터", "데이터전처리", "기술통계"],
    date: "2026-10-07"
  },
  {
    subject: "data-science",
    label: "작업환경 안내",
    title: "VS Code에서 R 실행하기",
    description: "R과 VS Code, R 확장, Google Antigravity 확장을 설치해 VS Code에서 R 스크립트를 한 줄씩 실행하는 작업환경을 만들기까지를 그림과 함께 따라 합니다.",
    href: "data-science/VScode-R-languageserver.html",
    tags: ["데이터과학", "개념정리", "R", "VSCode", "작업환경", "코딩에이전트"],
    date: "2026-10-11"
  },
  {
    subject: "statistics",
    label: "R 실습",
    title: "R을 이용한 평균검정",
    description: "VS Code에서 R로 데이터를 읽고 살펴보고 다듬은 뒤, 단일표본·독립표본·대응표본 t 검정을 실행해 p값과 효과크기를 확인하기까지를 데이터 준비와 분석 두 편으로 나누어 따라 합니다.",
    href: "statistics/prepare-for-ttest.html",
    parts: [
      { label: "데이터 준비", title: "t 검정을 위한 데이터 준비", href: "statistics/prepare-for-ttest.html" },
      { label: "분석", title: "모집단 평균에 대한 가설검정", href: "statistics/mean-test-with-r.html" }
    ],
    practice: true,
    tags: ["통계", "사례분석", "R", "데이터전처리", "가설검정", "t검정", "효과크기"],
    date: "2026-10-11"
  },
  {
    subject: "ai",
    label: "코딩 에이전트 실습",
    title: "MNIST 손글씨 분류기 만들기 - 펼친 숫자에서 합성곱까지",
    description: "손글씨 숫자 MNIST를 코딩 에이전트와 함께 PyTorch로 분류하며, 자료 보기와 분할, 학습 루프, 학습 곡선, 합성곱, 평가까지 딥러닝의 한 바퀴를 실제 학습 결과로 확인합니다.",
    href: "ai/mnist-classifier-practice.html",
    practice: true,
    tags: ["인공지능", "사례분석", "딥러닝", "이미지분류", "신경망", "합성곱", "코딩에이전트"],
    date: "2026-10-11"
  },
  {
    subject: "data-science",
    label: "인터랙티브 실습",
    title: "ggplot 을 이용한 시각화",
    description: "cars 자료로 가장 기본적인 ggplot() 그림을 그려 구성요소와 기본값을 읽고, 구성요소별 함수, theme()의 구조와 사용자화, showtext의 font_add_google()과 Noto Sans KR로 Windows·macOS 어디서나 한글 쓰기까지 R 코드와 코딩 에이전트 프롬프트를 함께 보며 익힙니다.",
    href: "data-science/ggplot-visualization.html",
    practice: true,
    tags: ["데이터과학", "시각화", "R", "ggplot2", "레이어문법", "테마", "한글글꼴"],
    date: "2026-10-25"
  },
  {
    subject: "statistics",
    label: "R 실습",
    title: "분산분석: 일원배치에서 혼합 설계까지",
    description: "세 개 이상의 평균을 비교할 때 왜 분산을 나누는지 제곱합 분해 그림으로 확인하고, R 내장 자료로 일원배치·이원배치·반복측정·혼합 설계의 가정 점검, 분산분석표, 사후검정과 교호작용을 R 코드와 코딩 에이전트 프롬프트로 따라 합니다.",
    href: "statistics/anova-with-r.html",
    practice: true,
    tags: ["통계", "사례분석", "R", "분산분석", "가설검정", "사후검정", "반복측정"],
    date: "2026-10-30"
  },
  {
    subject: "data-science",
    label: "작업환경 안내",
    title: "nvm과 Node.js, 에이전트 스킬 설치하기",
    description: "macOS·Linux의 nvm과 Windows의 NVM for Windows 2.0으로 Node.js 24를 설치하고, 코딩 에이전트 Antigravity가 Word 보고서를 만들 때 쓸 docx 스킬을 설치합니다.",
    href: "data-science/nvm-node-agent-skills.html",
    tags: ["데이터과학", "개념정리", "작업환경", "코딩에이전트", "Node.js", "nvm", "에이전트스킬"],
    date: "2026-10-30"
  },
  {
    subject: "data-science",
    label: "작업환경 안내",
    title: "Google Colab 사용하기",
    description: "웹 브라우저에서 Python과 R 노트북을 쓰는 Google Colab의 시작 방법과 화면 구성, 런타임 연결, 코드 셀과 텍스트 셀, 터미널을 그림과 함께 익히고 첫 노트북을 직접 작성해 봅니다.",
    href: "data-science/google-colab-basics.html",
    practice: true,
    tags: ["데이터과학", "개념정리", "작업환경", "GoogleColab", "주피터노트북", "GPU"],
    date: "2026-10-31"
  },
  {
    subject: "data-science",
    label: "작업환경 안내",
    title: "노트북에서 R 스크립트로",
    description: "Jupyter 노트북으로 R을 써 온 사람이 languageserver와 R 확장으로 VS Code와 R을 연결하고, 노트북 없이 R 스크립트를 코딩 에이전트가 터미널에서 실행하도록 작업 방식을 바꿉니다.",
    href: "data-science/jupyter-to-r-script.html",
    tags: ["데이터과학", "개념정리", "R", "VSCode", "작업환경", "코딩에이전트", "주피터노트북"],
    date: "2026-11-04"
  },
  {
    subject: "statistics",
    label: "R 실습",
    title: "범주형 자료의 가설검정",
    description: "멘델의 완두 9:3:3:1에서 출발해, 2025년 서울 사망 교통사고, 우울증 임상시험, 국민건강영양조사 2024 자료로 적합도·독립성 검정, 동질성 검정과 사전 동질성·공분산분석, Fisher 정확검정, 표준화 잔차, McNemar 검정을 따라가며, 코딩 에이전트 프롬프트로 분석 코드를 만들고 만들어진 코드와 결과에서 무엇을 확인할지 익힙니다.",
    href: "statistics/categorical-test-with-r.html",
    practice: true,
    tags: ["통계", "사례분석", "R", "가설검정", "범주형자료", "카이제곱검정", "효과크기"],
    date: "2026-11-08"
  },
  {
    subject: "data-science",
    label: "개념 정리",
    title: "살아남은 것만 보면 - 생존자 편향과 조건부 확률",
    description: "합격 수기와 돌아온 폭격기에서 보이지 않는 데이터를 찾고, 자연빈도 트리로 양성예측도와 베이즈 정리를 직접 계산하며 걸러진 데이터와 조건의 방향을 함께 확인합니다.",
    href: "data-science/survivorship-bias-conditional-probability.html",
    practice: true,
    tags: ["데이터과학", "개념정리", "생존자편향", "선택편향", "조건부확률", "베이즈정리", "기저율"],
    date: "2026-11-14"
  },
  {
    subject: "data-science",
    label: "개념 정리",
    title: "측정의 흔들림에서 회귀직선까지 - 정규분포로 여는 회귀분석",
    description: "갈릴레이의 등불부터 마이컬슨의 회전 거울까지 빛의 속도를 잰 역사를 그림으로 따라간 뒤, 마이컬슨이 빛의 속도를 백 번 잰 실측값으로 관측오차와 정규분포를 보고, 갈턴의 아버지–아들 키로 '아버지 키가 정해지면 아들 키는 직선 위의 값을 가운데로 종 모양으로 흩어진다'는 회귀분석의 관점과 예측 범위를 그림으로 익힙니다.",
    href: "data-science/normal-error-regression-intro.html",
    practice: true,
    tags: ["데이터과학", "시각화", "정규분포", "관측오차", "회귀분석", "예측"],
    date: "2026-11-18"
  },
  {
    subject: "statistics",
    label: "개념 정리",
    title: "회귀분석 - 상관에서 위계적 회귀까지",
    description: "갈턴의 아버지와 아들 키로 상관계수와 단순회귀를 보고, 잔차로 회귀의 가정을 점검한 뒤, 다중회귀, 더미변수, 자동차 연비 자료의 변수선택과 교호작용, 로지스틱 회귀, Beat the Blues 임상시험의 공분산분석, 위계적 회귀까지 하나의 회귀모형으로 이어 읽고, 절마다 분석–보고서 작성의 코딩 에이전트 프롬프트와 실제 결과 화면으로 결과 보고를 쓰는 법을 익힙니다.",
    href: "statistics/regression-analysis.html",
    practice: true,
    tags: ["통계", "개념정리", "회귀분석", "상관계수", "다중회귀", "로지스틱회귀", "공분산분석"],
    date: "2026-11-21"
  },
  {
    subject: "data-science",
    label: "개념 정리",
    title: "멘델의 독립 법칙은 조작일까? - 카이제곱 통계량 소개",
    description: "멘델이 센 완두 556개가 9:3:3:1이라는 이론과 맞는지 묻는 질문에서 출발해, 기대 개수와 관찰 개수의 어긋남을 숫자 하나(χ²)로 모으고, 이론이 맞는 세계의 반복 실험으로 우연의 흔들림을 본 뒤 카이제곱 분포가 왜 등장했는지와 표준정규분포의 제곱합이라는 정의, 자유도에 따라 달라지는 모양을 본 뒤 p값으로 판단하는 과정을 처음 배우는 사람의 눈높이로 손계산·그림·계산기로 따라간 뒤, 웰던의 실험처럼 주사위 12개를 20번에서 20만 번까지 던지는 컴퓨터 실험과 래비(2009)의 실제 기록으로 개수 차이·비율 차이·카이제곱 통계량을 견주고, R 실습 폴더에서 코딩 에이전트로 웰던의 실험을 재현합니다.",
    href: "data-science/mendel-chi-square-intro.html",
    practice: true,
    tags: ["데이터과학", "개념정리", "카이제곱검정", "범주형자료", "가설검정", "p값", "자유도"],
    date: "2026-11-22"
  },
  {
    subject: "statistics",
    label: "인포그래픽",
    title: "통계모형의 변수 지도 - 제3의 변수는 어디에 놓이는가",
    description: "독립·종속·매개·조절·교란·통제·공변량·잠재변수를 같은 틀의 경로 그림으로 견주고, 헷갈리는 통제·교란·공변량의 차이와 무엇을 모형에 넣고 넣지 말아야 하는지 보는 판별표, 변수별로 쓰는 분석을 한 장의 지도로 봅니다.",
    href: "statistics/variable-roles-map.html",
    tags: ["통계", "시각화", "교란변수", "매개효과", "조절효과", "공분산분석", "잠재변수"],
    date: "2026-11-30"
  },
  {
    subject: "statistics",
    label: "개념 정리",
    title: "여러 문항을 하나의 점수로 - 주성분 분석과 신뢰도",
    description: "국민건강영양조사 2024의 우울(PHQ-9)·불안(GAD-7) 문항으로, 점들을 가장 길게 펼치는 방향을 축을 돌려 찾으며 주성분 분석을 그림으로 이해하고, 요인분석과 무엇이 다른지 짚은 뒤, 합친 점수의 신뢰도를 크론바흐 알파로 확인해 보고하는 법을 코딩 에이전트 프롬프트로 익힙니다.",
    href: "statistics/pca-reliability.html",
    practice: true,
    tags: ["통계", "개념정리", "주성분분석", "요인분석", "신뢰도", "크론바흐알파", "잠재변수"],
    date: "2026-11-30"
  },
  {
    subject: "statistics",
    label: "R 실습",
    title: "순위로 하는 검정 - 비모수 검정과 순위상관",
    description: "값을 순위로 바꾸면 무엇이 남고 무엇을 잃는지 본 뒤, t 검정·분산분석·상관에 대응하는 Wilcoxon 부호순위, Mann–Whitney, Kruskal–Wallis, Friedman 검정과 Spearman·Kendall 순위상관을 실측 자료로 앞선 자료의 결과와 나란히 놓고 견주며, R 코드와 코딩 에이전트 프롬프트로 따라 합니다.",
    href: "statistics/nonparametric-rank-tests.html",
    practice: true,
    tags: ["통계", "사례분석", "R", "가설검정", "비모수검정", "순위상관", "효과크기"],
    date: "2026-11-30"
  },
  {
    subject: "data-science",
    label: "개념 정리",
    title: "이항분포와 포아송분포 - 세어 본 숫자는 어떻게 흩어지나",
    description: "시행을 하나씩 쌓아 이항분포가 만들어지는 과정과 정규분포에 다가가는 모습, 야구 경기를 잘게 쪼개고 576칸에 점을 흩뿌려 포아송분포가 만들어지는 과정을 움직이는 그림으로 따라가고, 웰던의 주사위, 알파 입자, 런던 비행폭탄, 2025 KBO 홈런 같은 실측 자료와 견주며 맞지 않을 때 어떤 조건이 깨졌는지 짚습니다.",
    href: "data-science/binomial-poisson-distributions.html",
    practice: true,
    tags: ["데이터과학", "시각화", "확률분포", "이항분포", "포아송분포", "정규분포"],
    date: "2026-11-30"
  },
  {
    subject: "data-science",
    label: "사례 분석",
    title: "뉴스로 읽는 네 분포 - 기사 속 숫자에 숨은 가정",
    description: "수능 표준점수, 지지율, 로또 1등 63명, 프로게이머 생일을 다룬 네 기사를 정규·이항·포아송·카이제곱분포로 다시 계산합니다. 기사 → 가정 → 계산 → 깨진 가정의 네 단계로 읽으며, 맞지 않을 때 무엇을 의심할지, 기준선을 바꾸면 결론이 어떻게 달라지는지 움직이는 그림으로 확인합니다.",
    href: "data-science/news-four-distributions.html",
    practice: true,
    tags: ["데이터과학", "사례분석", "확률분포", "정규분포", "이항분포", "포아송분포", "카이제곱검정"],
    date: "2026-11-30"
  }
];
