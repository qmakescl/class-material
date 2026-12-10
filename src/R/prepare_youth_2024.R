# 기말 레포트 뼈대(skeleton/final-sno/)에 넣을 2024년 청년삶실태조사 분석용 파일을 만든다.
# 실행: Rscript src/R/prepare_youth_2024.R   (저장소 루트에서)
#
# 입력 (datasets/youth-2024/, 재배포 불가라 커밋하지 않는다. datasets/youth-2024/README.md 참고)
#   2024_responses.csv                      응답자 15,098명 × 447개 변수. CP949, 첫 행은 한글 변수명
#   2024년_청년삶실태조사_파일설계서.xlsx   항목정보(변수 타입), 코드정보(코드와 라벨)
# 출력 (skeleton/final-sno/dataset/)
#   working/2024_youth.rds   tibble 15,098 × 447. 교육용으로 한시 배포하는 파일
#   variables.csv            변수 목록(번호, 영역, 변수명, 자료형, 응답 수, 범주). UTF-8
#
# 열 이름은 파일설계서의 항목명을 그대로 쓴다(원자료에서 ^ 로 바뀐 쉼표를 되돌림).
# 자료형은 파일설계서의 타입을 따른다.
#   코드형(Y) → factor. 범주 순서는 파일설계서 코드정보의 순서(제공 R 코드처럼 거꾸로 되지 않는다)
#   수치형(N) → numeric. 단위는 dataset/README.md 참고(금액은 만원)
#   텍스트형(T) → integer. 근무 시작 시기·그만둔 시기의 연, 월
# 결측 처리: 빈칸(비해당)은 NA. 전세보증금·월세 보증금의 999999 는 무응답으로 보고 NA.
# 설계서에 코드로 정의된 비해당·모름·부모 불명(na_codes 표)도 NA 로 바꾸고 범주에서 뺀다.
suppressPackageStartupMessages({
  library(readxl)
  library(tibble)
})

dir_in <- "datasets/youth-2024"
raw_csv <- file.path(dir_in, "2024_responses.csv")
codebook <- file.path(dir_in, "2024년_청년삶실태조사_파일설계서.xlsx")
dir_out <- "skeleton/final-sno/dataset"
out <- file.path(dir_out, "working", "2024_youth.rds")
out_vars <- file.path(dir_out, "variables.csv")

# 파일설계서: 항목정보(3행 머리말 뒤 표), 코드정보(1행 제목 뒤 표)
items <- read_excel(codebook, sheet = "항목정보", skip = 2, col_types = "text")
items <- items[grepl("^[0-9]+$", trimws(items$항목번호)), ]
codes <- read_excel(codebook, sheet = "코드정보", skip = 1, col_types = "text")
codes <- codes[!is.na(codes$코드번호), ]
items$항목명 <- trimws(items$항목명)
stopifnot(nrow(items) == 447, !anyDuplicated(items$항목명))

# 원자료는 모두 문자로 읽고, 앞뒤 공백을 지운 뒤 빈칸을 NA 로 바꾼다
raw <- read.csv(raw_csv, fileEncoding = "CP949", colClasses = "character",
                check.names = FALSE, na.strings = character(0))
stopifnot(nrow(raw) == 15098, ncol(raw) == 447,
          identical(gsub("^", ",", trimws(names(raw)), fixed = TRUE), items$항목명))

convert <- function(x, item) {
  x <- trimws(x)
  x[x == ""] <- NA
  switch(item$타입,
    Y = {
      cb <- codes[trimws(codes$코드번호) == trimws(item$코드번호), ]
      lv <- trimws(cb$코드)
      bad <- setdiff(unique(na.omit(x)), lv)
      if (length(bad)) stop(item$항목명, ": 설계서에 없는 코드 ", paste(bad, collapse = ", "))
      factor(x, levels = lv, labels = trimws(cb$`코드의미 및 단위`))
    },
    N = as.numeric(x),
    T = as.integer(x),
    stop(item$항목명, ": 알 수 없는 타입 ", item$타입))
}

youth <- as_tibble(setNames(
  lapply(seq_len(nrow(items)), function(i) convert(raw[[i]], items[i, ])),
  items$항목명))

# 무응답 표시로 보이는 999999 (README "분석 전에 손볼 점" 2)
for (v in c("전세보증금", "보증금이 있는 월세 - 보증금")) {
  youth[[v]][youth[[v]] %in% 999999] <- NA
}

# 질문의 답이 아닌 코드(비해당·모름·부모 불명)는 NA 로 바꾸고 범주에서 뺀다 (README "결측").
# "해당 없음"이라도 응답 자체인 것(가구유형, 장애여부, 인턴 등)과 "모르겠다", "없음", "기타"는 남긴다.
# 건수는 원자료 기준이며, 다르면 멈춘다.
na_codes <- tribble(
  ~변수,                            ~라벨,                 ~건수,
  "부의 최종학력",                  "해당 없음(부 불명)",   626,
  "모의 최종학력",                  "해당 없음(모 불명)",   376,
  "부의 주된 경제활동 상태",        "해당 없음(부 불명)",  1249,
  "모의 주된 경제활동 상태",        "해당 없음(모 불명)",   552,
  "부모 출생 국적",                 "해당없음",              16,
  "졸업 고등학교 유형",             "비해당",               101,
  "현재 연애 여부(유배우 포함)",    "비해당(유배우)",      2131,
  "향후 결혼 계획(유배우 포함)",    "비해당(유배우)",      2131,
  "가장 필요한 주거 정책 - 1순위",  "모름/무응답",            0,
  "가장 필요한 주거 정책 - 2순위",  "모름/무응답",            0
)
for (i in seq_len(nrow(na_codes))) {
  v <- na_codes$변수[i]; lab <- na_codes$라벨[i]; x <- youth[[v]]
  stopifnot(lab %in% levels(x), sum(x == lab, na.rm = TRUE) == na_codes$건수[i])
  youth[[v]] <- factor(x, levels = setdiff(levels(x), lab))
}

# 점검: 개인가중치 합(약 976만), 새로 생긴 NA 는 위에서 일부러 바꾼 것뿐
stopifnot(abs(sum(youth[["가중치(WT)_모집단 기준(개인)"]]) - 9763701) < 1)
n_na_raw <- sapply(raw, function(x) sum(trimws(x) == ""))
n_na_new <- sapply(youth, function(x) sum(is.na(x)))
n_na_new[c("전세보증금", "보증금이 있는 월세 - 보증금")] <-
  n_na_new[c("전세보증금", "보증금이 있는 월세 - 보증금")] - c(12, 5)
n_na_new[na_codes$변수] <- n_na_new[na_codes$변수] - na_codes$건수
stopifnot(all(n_na_raw == n_na_new))

dir.create(dirname(out), showWarnings = FALSE)
saveRDS(youth, out)

# 변수 목록. 영역은 조사표의 부문을 따라 변수 번호로 나눈다(dataset/README.md "변수 구성").
area <- cut(seq_len(ncol(youth)),
            breaks = c(0, 57, 126, 180, 205, 303, 360, 412, 445, 447),
            labels = c("인적사항·가구", "주거", "건강", "교육훈련", "노동",
                       "관계 및 참여", "사회인식/미래설계", "경제", "가중치"))
vars <- data.frame(
  번호 = seq_len(ncol(youth)),
  영역 = area,
  변수명 = names(youth),
  자료형 = vapply(youth, function(x) class(x)[1], ""),
  응답수 = vapply(youth, function(x) sum(!is.na(x)), 0L),
  범주 = vapply(youth, function(x)
    if (is.factor(x)) paste(levels(x), collapse = " | ") else "", ""),
  check.names = FALSE)
write.csv(vars, out_vars, row.names = FALSE, fileEncoding = "UTF-8")
# Excel에서 열어도 한글이 깨지지 않도록 UTF-8 BOM을 앞에 붙인다(readr::read_csv는 BOM을 알아서 건너뛴다)
bytes <- readBin(out_vars, "raw", file.size(out_vars))
writeBin(c(as.raw(c(0xef, 0xbb, 0xbf)), bytes), out_vars)

cat("저장:", out, ",", out_vars, "\n")
cat("크기:", nrow(youth), "행 ×", ncol(youth), "열\n")
print(table(vars$자료형))
