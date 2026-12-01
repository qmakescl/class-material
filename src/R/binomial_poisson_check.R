# 이항분포와 포아송분포(docs/data-science/binomial-poisson-distributions.html) 본문의 수치를 다시 계산한다.
# 실행: Rscript src/R/binomial_poisson_check.R   (저장소 루트에서, 추가 패키지 없음)
# 실측 자료의 출처: Pearson(1900), Geissler(1889), Rutherford & Geiger(1910), Clarke(1946), Bortkiewicz(1898),
# 2025 KBO 는 src/python/prepare_kbo_homeruns.py 의 결과.
hr <- function(s) cat("\n====", s, "====\n")
cat(R.version.string, "\n")
k12 <- 0:12
mv <- function(o, k = seq_along(o) - 1) { m <- sum(k * o) / sum(o); c(n = sum(o), mean = m, var = sum(k^2 * o) / sum(o) - m^2) }

hr("02 이항분포 만들기")
print(dbinom(0:3, 3, 1/3)); print(choose(3, 0:3))
cat("Binom(12,1/3) 평균", 12/3, " sd", sqrt(12 * 1/3 * 2/3), " P(4)", dbinom(4, 12, 1/3), "\n")

hr("03 웰던과 작센")
weldon <- c(185, 1149, 3265, 5475, 6114, 5194, 3067, 1331, 403, 105, 14, 4, 0)
saxony <- c(3, 24, 104, 286, 670, 1033, 1343, 1112, 829, 478, 181, 45, 7)
for (nm in c("weldon", "saxony")) {
  o <- get(nm); s <- mv(o); cat(nm, s, " p^", s["mean"] / 12, " 이항 분산", 12 * s["mean"]/12 * (1 - s["mean"]/12), "\n")
}
p <- mv(weldon)["mean"] / 12
gof <- function(o, e, df) { x <- sum((o - e)^2 / e); cat("chisq", x, "df", df, "p", pchisq(x, df, lower.tail = FALSE), "\n") }
g11 <- function(v) c(v[1:10], sum(v[11:13]))          # 끝 세 칸을 합친다
gof(g11(weldon), g11(26306 * dbinom(k12, 12, 1/3)), 10)
gof(g11(weldon), g11(26306 * dbinom(k12, 12, p)), 9)
print(round(26306 * dbinom(k12, 12, 1/3) - weldon, 1)); print(round(6115 * dbinom(k12, 12, mv(saxony)["mean"]/12), 1))

hr("04 정규 근사")
for (a in list(c(12, 1/3), c(100, .5), c(100, .02))) {
  n <- a[1]; pp <- a[2]; m <- n * pp; s <- sqrt(m * (1 - pp)); k <- 0:n
  cat("n", n, "p", pp, "평균", m, "sd", s, " 누적확률 최대 차이(보정)", max(abs(pbinom(k, n, pp) - pnorm(k + .5, m, s))), "\n")
}
cat("Weldon P(X<=4) 정확", pbinom(4, 12, 1/3), " 보정 없음", pnorm(4, 4, sqrt(8/3)), " 보정", pnorm(4.5, 4, sqrt(8/3)), "\n")
cat("n=100,p=.02: 정규가 0보다 작은 쪽에 두는 확률", pnorm(-.5, 2, sqrt(1.96)), " 이항 P(0)", dbinom(0, 100, .02), " 포아송", dpois(0, 2), "\n")

hr("05 시간을 쪼개기: KBO 2025")
kbo <- c(160, 222, 178, 80, 46, 22, 7, 4, 0, 1); s <- mv(kbo); lam <- unname(s["mean"]); print(c(s, hr = sum(kbo * 0:9)))
cat("타석당 홈런", 1191 / 55995, " 경기당 타석", 55995 / 720, "\n")
for (n in c(3, 6, 9, 18, 36, 78, 1000)) cat(sprintf("n %4d  p %.4f  이항과 포아송 최대 차이 %.4f  P(0) %.4f  P(2) %.4f | k=2 조각: %.4f %.4f %.4f %.4f\n",
  n, lam/n, max(abs(dbinom(0:n, n, lam/n) - dpois(0:n, lam))), dbinom(0, n, lam/n), dbinom(2, n, lam/n),
  (n - 1)/n, lam^2/2, (1 - lam/n)^n, (1 - lam/n)^-2))
cat("포아송 P(0..3)", dpois(0:3, lam), "\n")

hr("06 비행폭탄")
e <- 576 * c(dpois(0:4, 537/576), ppois(4, 537/576, lower.tail = FALSE)); print(round(e, 2)); gof(c(229, 211, 93, 35, 7, 1), e, 4)
v1 <- c(229, 211, 93, 35, 7, 0, 0, 1)                  # 5 이상인 한 칸은 총 537에 맞추면 7발
cat("5+ 칸의 폭탄 수", 537 - sum(0:4 * c(229, 211, 93, 35, 7)), "\n"); print(mv(v1))

hr("07 람다")
for (l in c(1, 4, 25)) cat(l, "정규와 최대 차이", max(abs(ppois(0:100, l) - pnorm(0:100 + .5, l, sqrt(l)))), "\n")

hr("08 실측 자료")
rg <- c(57, 203, 383, 525, 532, 408, 273, 139, 45, 27, 10, 4, 0, 1, 1); horse <- c(144, 91, 32, 11, 2)
for (nm in c("rg", "v1", "horse", "kbo")) { s <- mv(get(nm)); cat(nm, s, " 분산/평균", s["var"] / s["mean"], "\n"); print(round(s["n"] * dpois(seq_along(get(nm)) - 1, s["mean"]), 1)) }
print(mv(c(109, 65, 22, 3, 1)))
cat("프로이센 기대 0~3명", round(280 * dpois(0:3, .7), 1), " 4명 이상", 280 * ppois(3, .7, lower.tail = FALSE), "\n")
cat("KBO 5개 이상: 관찰", sum(kbo[6:10]), " 포아송", 720 * ppois(4, lam, lower.tail = FALSE), "\n")

hr("03·08 일상 사례의 손계산 예")
cat("찍기 10문제: 평균", 10 * .2, " sd", sqrt(10 * .2 * .8), " P(0)", dbinom(0, 10, .2), " P(X>=6)", pbinom(5, 10, .2, lower.tail = FALSE), "\n")
cat("편의점 lambda 3: P(0)", dpois(0, 3), " P(X>=6)", ppois(5, 3, lower.tail = FALSE), " lambda 9: P(0)", dpois(0, 9), "\n")

hr("11 확인 문제")
cat(dbinom(2, 5, .2), ppois(0, 2), 1 - ppois(1, 2), sqrt(100 * .3 * .7), pnorm(39.5, 30, sqrt(21), lower.tail = FALSE), pbinom(39, 100, .3, lower.tail = FALSE), "\n")
