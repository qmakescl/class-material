# 「뉴스로 읽는 네 분포」(docs/data-science/news-four-distributions.html) 본문의 수치를 다시 계산한다.
# 실행: Rscript src/R/news_distributions_check.R   (저장소 루트에서, 추가 패키지 없음)
# 앞서 uv run python src/python/prepare_news_distributions.py 로 수능 CSV 를 만들어 둔다.
hr <- function(s) cat("\n====", s, "====\n")
cat(R.version.string, "\n")

hr("02 수능 표준점수와 정규분포")
sn <- read.csv("docs/downlodable/수능-2026-표준점수.csv", fileEncoding = "UTF-8-BOM")
names(sn) <- c("area", "score", "n")
cuts <- list("국어" = c(133, 147), "수학" = c(128, 139))
for (a in names(cuts)) {
  d <- sn[sn$area == a, ]; N <- sum(d$n); m <- sum(d$score * d$n) / N; s <- sqrt(sum((d$score - m)^2 * d$n) / N)
  cat(a, "N", N, " 평균", round(m, 2), " 표준편차", round(s, 2), " 최저", min(d$score), " 최고", max(d$score), "\n")
  for (x in cuts[[a]]) {
    z <- (x - 0.5 - 100) / 20; p <- pnorm(z, lower.tail = FALSE)
    cat("  ", x, "점 이상: z", z, " 정규", round(100 * p, 2), "% (", round(N * p), "명)  실제",
        round(100 * sum(d$n[d$score >= x]) / N, 3), "% (", sum(d$n[d$score >= x]), "명)\n")
  }
  for (k in 1:2) cat("   평균 ±", k, "표준편차 안: 실제",
    round(100 * sum(d$n[abs(d$score - 100) <= 20 * k]) / N, 1), "% 정규",
    round(100 * (pnorm((20 * k + 0.5) / 20) - pnorm(-(20 * k + 0.5) / 20)), 1), "%\n")
}

hr("03 지지율과 이항분포")
n <- 1000
cat("오차 한계 p=.5:", 1.96 * sqrt(.25 / n), "  p=.41:", 1.96 * sqrt(.41 * .59 / n), "\n")
cat("p=.4 일 때 표준편차(명)", sqrt(n * .4 * .6), " P(410명 이상)", pbinom(409, n, .4, lower.tail = FALSE),
    " 369~431명 안", pbinom(431, n, .4) - pbinom(368, n, .4), "\n")
se2 <- sqrt(.40 * .60 / n + .41 * .59 / n)
cat("두 주 차이 1%p 의 표준오차", se2, " z", .01 / se2, "\n")
se1 <- sqrt((.41 + .50 - (.41 - .50)^2) / n)
cat("같은 조사 안 41 대 50 의 표준오차", se1, " z", .09 / se1, "\n")

hr("04 로또와 포아송분포")
N <- 1.1e8; C <- choose(45, 6); lam <- N / C
cat("조합", C, " lambda", lam, " sd", sqrt(lam), " P(X>=63)", ppois(62, lam, lower.tail = FALSE), "\n")
q <- qpois(c(.025, .975), lam); cat("가운데 95% 범위", q, " P(X>=20)", ppois(19, lam, lower.tail = FALSE), "\n")
sh <- c(auto = .664, manual = .296, semi = .040); L <- lam * sh
cat("lambda 나누기", round(L, 2), "\n")
cat("자동 P(X>=11)", ppois(10, L["auto"], lower.tail = FALSE), " 수동 P(X>=52)", ppois(51, L["manual"], lower.tail = FALSE),
    " 수동 P(X>=48)", ppois(47, L["manual"], lower.tail = FALSE), " 반자동 P(0)", dpois(0, L["semi"]), "\n")

hr("05 프로게이머 생일과 카이제곱")
O <- c(3615, 3715, 3910, 3825); tot <- sum(O)
cat("균등", tot / 4, "\n"); print(chisq.test(O))
r <- c(1.006, 1.000, .985, 1.010); E <- O / r
cat("반올림된 관찰/기대 비로 되짚은 기대", round(E), " 합", sum(E), " 카이제곱", sum((O - E)^2 / E), "\n")
cat("논문 1.38 의 p", pchisq(1.38, 3, lower.tail = FALSE), "  9.16", pchisq(9.16, 3, lower.tail = FALSE),
    "  16.79", pchisq(16.79, 3, lower.tail = FALSE), "  임계값", qchisq(.95, 3), "\n")
cat("달 길이 기준(90,91,92,92일)\n"); print(chisq.test(O, p = c(90, 91, 92, 92) / 365))
cat("Cramer V", sqrt(13.1746 / tot / 3), "\n")
cat("같은 비율로 1/10 이었다면", 13.1746 / 10, "\n")

hr("10 확인 문제")
cat("1) 국어 120점 z", (120 - 100) / 20, " 위쪽", 1 - pnorm(1), "\n")
cat("2) n=2000 오차", 1.96 * sqrt(.25 / 2000), "  n=500", 1.96 * sqrt(.25 / 500), "\n")
cat("3) P(0 | lambda)", exp(-lam), "  lambda=13.5 에서 30명 이상", ppois(29, lam, lower.tail = FALSE), "\n")
