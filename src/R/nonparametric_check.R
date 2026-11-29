# 순위로 하는 검정(docs/statistics/nonparametric-rank-tests.html)의 수치를 계산하고,
# 그림이 쓰는 자료 docs/assets/data/nonparametric.js 를 만든다.
# 실행: Rscript src/R/nonparametric_check.R   (저장소 루트에서)
# 필요: HSAUR3 (BtheB), MASS (Animals). 나머지 자료는 R 내장(sleep, PlantGrowth, ?friedman.test 의 RoundingTimes).
# Wilcoxon 검정은 모두 exact = FALSE 로 구한다. R 4.6.0 부터 동점이 있어도 정확 p값을 기본으로 내므로,
# 인수를 정하지 않으면 R 버전에 따라 통계량과 p값이 달라진다.
hr <- function(s) cat("\n====", s, "====\n")
options(width = 120)
cat(R.version.string, "\n")

hr("02 대응표본: sleep")
d10 <- round(10 * (sleep$extra[sleep$group == 2] - sleep$extra[sleep$group == 1]))   # 0.1시간 단위 정수
signed <- function(v10) {
  nz <- v10[v10 != 0]; rk <- rank(abs(nz)); V <- sum(rk[nz > 0])
  # 정확한 영분포: 부호 2^n 가지를 모두 나열한다
  g <- as.matrix(expand.grid(rep(list(0:1), length(nz)))) %*% rk
  tab <- table(g); mu <- sum(rk) / 2
  list(nz = nz, rk = rk, V = V, dist = tab, exact = mean(abs(g - mu) >= abs(V - mu) - 1e-9),
       z = wilcox.test(nz, exact = FALSE), t = t.test(v10 / 10))
}
s1 <- signed(d10); s0 <- signed(d10[d10 != 46])
for (s in list(s1, s0)) cat("n0 아님", length(s$nz), " 순위", s$rk, " V", s$V, " 정확 p", s$exact, " 근사 p", s$z$p.value,
                            " t", s$t$statistic, "df", s$t$parameter, "p", s$t$p.value, " CI", s$t$conf.int, "평균", mean(s$t$estimate), "\n")
cat("중앙값", median(d10) / 10, " Shapiro p", shapiro.test(d10)$p.value, "\n")
print(wilcox.test(d10 / 10, exact = FALSE, conf.int = TRUE))
cat("기본 설정(exact 생략):\n"); print(suppressWarnings(wilcox.test(d10)))
cat("부호검정 p", binom.test(sum(d10 > 0), sum(d10 != 0))$p.value, " 순위쌍 이연상관 r", (s1$V - (sum(s1$rk) - s1$V)) / sum(s1$rk), "\n")

hr("03 독립표본: BtheB 2개월 BDI")
data("BtheB", package = "HSAUR3")
b <- subset(BtheB, !is.na(bdi.2m)); b$treatment <- factor(b$treatment, levels = c("TAU", "BtheB"))
print(aggregate(bdi.2m ~ treatment, b, function(v) c(n = length(v), mean = mean(v), sd = sd(v), med = median(v),
      q1 = quantile(v, .25), q3 = quantile(v, .75), sh = shapiro.test(v)$p.value)))
print(tapply(rank(b$bdi.2m), b$treatment, function(v) c(sum = sum(v), mean = mean(v))))
mw <- wilcox.test(bdi.2m ~ treatment, b, exact = FALSE, conf.int = TRUE); print(mw)
print(t.test(bdi.2m ~ treatment, b))
tau <- sort(b$bdi.2m[b$treatment == "TAU"]); cbt <- sort(b$bdi.2m[b$treatment == "BtheB"])
o <- outer(tau, cbt, "-"); wins <- c(tau = sum(o > 0), tie = sum(o == 0), cbt = sum(o < 0))
print(wins); U <- wins["tau"] + wins["tie"] / 2
cat("U", U, " 쌍", length(o), " P(TAU > BtheB)", U / length(o), " r_rb", 2 * U / length(o) - 1, " 쌍 차이 중앙값", median(o), "\n")

hr("04 세 집단: PlantGrowth")
pg <- PlantGrowth; rk <- rank(pg$weight); N <- nrow(pg)
kw <- kruskal.test(weight ~ group, pg); print(kw)
Rm <- tapply(rk, pg$group, mean); print(rbind(합 = tapply(rk, pg$group, sum), 평균 = Rm, 중앙값 = tapply(pg$weight, pg$group, median)))
tie <- sum(table(rk)^3 - table(rk)); H0 <- 12 / (N * (N + 1)) * sum(10 * (Rm - (N + 1) / 2)^2)
cat("보정 전 H", H0, " 보정 H", H0 / (1 - tie / (N^3 - N)), " eps2", kw$statistic / (N - 1), "\n")
dunn <- function() { s2 <- (N * (N + 1) / 12) - tie / (12 * (N - 1)); p <- combn(levels(pg$group), 2)
  z <- apply(p, 2, function(v) (Rm[v[2]] - Rm[v[1]]) / sqrt(s2 * (1 / 10 + 1 / 10)))
  data.frame(쌍 = apply(p, 2, paste, collapse = "-"), z = z, p = 2 * pnorm(-abs(z)), holm = p.adjust(2 * pnorm(-abs(z)), "holm")) }
print(dunn(), digits = 4); print(summary(aov(weight ~ group, pg)))

hr("05 반복측정: RoundingTimes")
RT <- matrix(c(5.40, 5.50, 5.55, 5.85, 5.70, 5.75, 5.20, 5.60, 5.50, 5.55, 5.50, 5.40, 5.90, 5.85, 5.70, 5.45, 5.55, 5.60,
  5.40, 5.40, 5.35, 5.45, 5.50, 5.35, 5.25, 5.15, 5.00, 5.85, 5.80, 5.70, 5.25, 5.20, 5.10, 5.65, 5.55, 5.45, 5.60, 5.35, 5.45,
  5.05, 5.00, 4.95, 5.50, 5.50, 5.40, 5.45, 5.55, 5.50, 5.55, 5.55, 5.35, 5.45, 5.50, 5.55, 5.50, 5.45, 5.25, 5.65, 5.60, 5.40,
  5.70, 5.65, 5.55, 6.30, 6.30, 6.25), ncol = 3, byrow = TRUE, dimnames = list(1:22, c("Round Out", "Narrow Angle", "Wide Angle")))
RT100 <- round(RT * 100)
rr <- t(apply(RT100, 1, rank)); fr <- friedman.test(RT100); print(fr)
print(rbind(합 = colSums(rr), 평균순위 = colMeans(rr), 평균 = colMeans(RT), 중앙값 = apply(RT, 2, median)))
cat("Kendall W", fr$statistic / (22 * 2), " 와이드가 가장 빠른 선수", sum(rr[, 3] == 1), " 동점 있는 선수", sum(apply(rr, 1, function(v) any(v %% 1 != 0))), "\n")
l <- data.frame(t = c(RT100), m = factor(rep(colnames(RT), each = 22), levels = colnames(RT)), p = factor(rep(1:22, 3)))
print(pairwise.wilcox.test(l$t, l$m, paired = TRUE, p.adjust.method = "holm", exact = FALSE))
print(pairwise.wilcox.test(l$t, l$m, paired = TRUE, p.adjust.method = "holm"))      # R 4.6 기본(정확)
print(pairwise.wilcox.test(l$t / 100, l$m, paired = TRUE, p.adjust.method = "holm"))  # 초 단위 소수: 부동소수점
print(summary(aov(t ~ m + Error(p / m), l)))

hr("06 순위상관: Animals")
A <- MASS::Animals; dino <- rownames(A) %in% c("Dipliodocus", "Triceratops", "Brachiosaurus")
cr <- function(x, m) { k <- suppressWarnings(cor.test(x[, 1], x[, 2], method = m, exact = FALSE)); c(unname(k$estimate), k$p.value) }
three <- function(x) c(pearson = cr(x, "pearson"), logp = cr(log10(x), "pearson"), spearman = cr(x, "spearman"), kendall = cr(x, "kendall"))
ca <- three(A); cn <- three(A[!dino, ]); print(rbind(전체 = ca, 공룡제외 = cn), digits = 4)
p <- combn(nrow(A), 2); s <- sign(A$body[p[1, ]] - A$body[p[2, ]]) * sign(A$brain[p[1, ]] - A$brain[p[2, ]]); print(table(s))
print(suppressWarnings(cor.test(A$body, A$brain, method = "spearman", exact = FALSE)))
print(suppressWarnings(cor.test(A$body, A$brain, method = "kendall", exact = FALSE)))
g <- read.delim("datasets/galton/Galton.tsv"); g <- g[g$Gender == "M", ]
cat("갈턴 아버지–아들", nrow(g), sapply(c("pearson", "spearman", "kendall"), function(m) cor(g$Father, g$Height, method = m)), "\n")

hr("자료 파일")
j <- function(v) paste0("[", paste(v, collapse = ","), "]"); q <- function(v) paste0("\"", v, "\"")
sj <- function(s) sprintf("{\"t\":%.3f,\"df\":%d,\"tp\":%.4f,\"V\":%g,\"exact\":%.4f,\"approx\":%.4f,\"total\":%d,\"k\":%s,\"n\":%s}", s$t$statistic,
  s$t$parameter, s$t$p.value, s$V, s$exact, s$z$p.value, 2^length(s$nz), j(names(s$dist)), j(as.integer(s$dist)))
cj <- function(v) sprintf("{\"pearson\":%.3f,\"logp\":%.3f,\"spearman\":%.3f,\"kendall\":%.3f}", v[1], v[3], v[5], v[7])
kor <- c("산비버", "소", "회색늑대", "염소", "기니피그", "디플로도쿠스", "아시아코끼리", "당나귀", "말", "원숭이(potar)", "고양이", "기린",
         "고릴라", "사람", "아프리카코끼리", "트리케라톱스", "붉은털원숭이", "캥거루", "골든햄스터", "생쥐", "토끼", "양", "재규어",
         "침팬지", "쥐", "브라키오사우루스", "두더지", "돼지")
writeLines(c("/* 생성 파일: src/R/nonparametric_check.R 이 만든다. 손으로 고치지 않는다.",
  "   sleep, PlantGrowth, RoundingTimes(?friedman.test): R / BtheB: HSAUR3 / Animals: MASS */", "window.NPAR = {",
  paste0("sleep:{d:", j(d10 / 10), ",all:", sj(s1), ",no46:", sj(s0), "},"),
  paste0("btheb:{tau:", j(tau), ",cbt:", j(cbt), "},"),
  paste0("plant:{g:", j(as.integer(pg$group)), ",y:", j(pg$weight), "},"),
  paste0("base:", j(apply(RT, 1, j)), ","),
  paste0("animals:{name:", j(q(kor)), ",body:", j(A$body), ",brain:", j(A$brain), ",dino:", j(as.integer(dino)), ",all:", cj(ca), ",nodino:", cj(cn), "}"),
  "};"), "docs/assets/data/nonparametric.js", useBytes = TRUE)
