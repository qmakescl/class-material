# 여러 문항을 하나의 점수로(docs/statistics/pca-reliability.html)의 수치를 계산하고,
# 그림과 위젯이 쓰는 집계 자료 docs/assets/data/knhanes24-phq-gad.js 를 만든다.
# 실행: Rscript src/R/reliability_check.R   (저장소 루트에서)
# 필요: haven, psych (GPArotation). 자료: datasets/categorical/hn24_all.sas7bdat (재배포 불가, 로컬 전용)
# 내보내는 것은 응답 수, 평균, 공분산행렬 같은 집계값뿐이다. 개인 단위 값은 내보내지 않는다.
suppressPackageStartupMessages({library(haven); library(psych)})
hr <- function(s) cat("\n====", s, "====\n")
options(width = 150)

phq <- paste0("BP_PHQ_", 1:9); gad <- paste0("BP_GAD_", 1:7); items <- c(phq, gad)
x <- as.data.frame(read_sas("datasets/categorical/hn24_all.sas7bdat",
                            col_select = c("age", "sex", "mh_PHQ_S", "mh_GAD_S", all_of(items))))
hr("걸러 내기")
a <- x[x$age >= 19, ]
valid <- function(v) apply(a[v], 1, function(r) all(r %in% 0:3))   # 9 = 모름·무응답, NA = 결측
okp <- valid(phq); okg <- valid(gad)
cat("전체", nrow(x), " 19세 이상", nrow(a), " PHQ 모두", sum(okp), " GAD 모두", sum(okg), " 둘 다", sum(okp & okg), "\n")
d <- a[okp & okg, ]
stopifnot(all(rowSums(d[phq]) == d$mh_PHQ_S), all(rowSums(d[gad]) == d$mh_GAD_S))   # 공식 총점과 대조
n <- nrow(d); cat("성별", table(d$sex), " 나이", range(d$age), " 탈락", nrow(a) - n, "\n")
cat("총점 0점 비율 PHQ", mean(rowSums(d[phq]) == 0), " GAD", mean(rowSums(d[gad]) == 0), "\n")
print(round(cbind(mean = colMeans(d[items]), sd = sapply(d[items], sd), zero = colMeans(d[items] == 0)), 3))

hr("상관")
R <- cor(d[items]); C <- cov(d[items]); off <- function(m) m[lower.tri(m)]
cat("PHQ 안", range(off(R[phq, phq])), mean(off(R[phq, phq])), "\nGAD 안", range(off(R[gad, gad])), mean(off(R[gad, gad])),
    "\nPHQ-GAD 사이", range(R[phq, gad]), mean(R[phq, gad]), "\n")

pca <- function(v) {                       # 상관행렬 주성분: 고윳값과 적재값(부호는 첫 성분 합이 양수)
  e <- eigen(cor(d[v])); L <- e$vectors %*% diag(sqrt(e$values))
  L <- sweep(L, 2, ifelse(colSums(L) < 0, -1, 1), "*"); rownames(L) <- v
  list(val = e$values, L = L)
}
for (nm in c("phq", "gad", "items")) {
  v <- get(nm); p <- pca(v); hr(paste("주성분", nm))
  cat("고윳값", round(p$val, 3), "\n비율", round(p$val / length(v), 3), "\n누적", round(cumsum(p$val) / length(v), 3), "\n")
  print(round(p$L[, 1:min(3, length(v))], 2))
}
hr("평행분석 (고윳값, 무작위 자료 95백분위)")
set.seed(20241130); rnd <- list()
pa <- function(v, B = 500) { k <- length(v)
  s <- replicate(B, eigen(cor(sapply(d[v], sample)), only.values = TRUE)$values); apply(s, 1, quantile, .95) }
for (nm in c("phq", "gad", "items")) { v <- get(nm); cat(nm, "\n"); rnd[[nm]] <- pa(v); print(round(rbind(obs = pca(v)$val, rand = rnd[[nm]]), 3)[, 1:min(5, length(v))]) }

hr("요인분석 (최대우도)")
for (nm in c("phq", "gad")) { f <- factanal(d[get(nm)], 1); lam <- as.numeric(f$loadings)
  cat(nm, " 적재값", round(lam, 2), "\n  오메가", sum(lam)^2 / (sum(lam)^2 + sum(1 - lam^2)), "\n")
  print(round(cbind(PCA = pca(get(nm))$L[, 1], FA = lam), 2)) }
f2 <- fa(d[items], 2, fm = "ml", rotate = "oblimin"); print(f2$loadings, cutoff = 0); print(round(f2$Phi, 3))

hr("알파")
alpha_cov <- function(S) { k <- nrow(S); k / (k - 1) * (1 - sum(diag(S)) / sum(S)) }
feldt <- function(al, n, k, level = .95) { q <- (1 - level) / 2
  c(1 - (1 - al) * qf(1 - q, n - 1, (n - 1) * (k - 1)), 1 - (1 - al) * qf(q, n - 1, (n - 1) * (k - 1))) }
for (nm in c("phq", "gad", "items")) { v <- get(nm); S <- C[v, v]; k <- length(v); al <- alpha_cov(S)
  rb <- mean(off(R[v, v]))
  cat(sprintf("%s: k=%d 문항분산합=%.4f 총점분산=%.4f 비대각합=%.4f 비대각비율=%.4f alpha=%.4f 표준화=%.4f 평균상관=%.3f CI[%.3f, %.3f]\n",
              nm, k, sum(diag(S)), sum(S), sum(S) - sum(diag(S)), 1 - sum(diag(S)) / sum(S), al, k * rb / (1 + (k - 1) * rb), rb,
              feldt(al, n, k)[1], feldt(al, n, k)[2]))
  if (nm != "items") { tot <- rowSums(d[v])
    print(round(t(sapply(v, function(i) c(rest = cor(d[[i]], tot - d[[i]]), drop = alpha_cov(C[setdiff(v, i), setdiff(v, i)])))), 3)) } }
cat("측정의 표준오차 PHQ", sd(rowSums(d[phq])) * sqrt(1 - alpha_cov(C[phq, phq])), " 총점 sd", sd(rowSums(d[phq])),
    "평균", mean(rowSums(d[phq])), "\nGAD", sd(rowSums(d[gad])) * sqrt(1 - alpha_cov(C[gad, gad])), sd(rowSums(d[gad])), mean(rowSums(d[gad])), "\n")
cat("PHQ-GAD 총점 상관", cor(rowSums(d[phq]), rowSums(d[gad])), " PC1과 총점 상관 PHQ",
    cor(scale(d[phq]) %*% eigen(R[phq, phq])$vectors[, 1], rowSums(d[phq])), " GAD", cor(scale(d[gad]) %*% eigen(R[gad, gad])$vectors[, 1], rowSums(d[gad])), "\n")
cat("표본 크기별 Feldt 95% CI (alpha .81, 9문항):\n"); for (m in c(30, 100, 300, n)) cat(m, round(feldt(alpha_cov(C[phq, phq]), m, 9), 3), "\n")
cat("짧은 척도: PHQ-2", alpha_cov(C[phq[1:2], phq[1:2]]), " GAD-2", alpha_cov(C[gad[1:2], gad[1:2]]), "\n")
hr("부분집합 평균 알파")
sub <- function(v) sapply(2:length(v), function(k) { m <- combn(v, k, function(s) alpha_cov(C[s, s])); c(min(m), mean(m), max(m)) })
print(round(sub(phq), 3)); print(round(sub(gad), 3))
hr("상관 0인 두 묶음 (산술 예시: 6+6문항, 묶음 안 상관 .6)")
B <- matrix(0, 12, 12); B[1:6, 1:6] <- .6; B[7:12, 7:12] <- .6; diag(B) <- 1; cat(alpha_cov(B), "\n")

hr("다분상관"); pol <- list()
for (nm in c("phq", "gad")) { pc <- polychoric(d[get(nm)])$rho; pol[[nm]] <- eigen(pc)$values; lam <- as.numeric(fa(pc, 1, n.obs = n, fm = "minres")$loadings)
  cat(nm, "순서형 알파", alpha_cov(pc), " 순서형 오메가", sum(lam)^2 / (sum(lam)^2 + sum(1 - lam^2)), " 고윳값", round(eigen(pc)$values[1:3], 2), "\n") }
hr("psych::alpha, bfi 역문항")
print(psych::alpha(d[phq], n.iter = 1)$total)
b <- na.omit(psych::bfi[paste0("A", 1:5)]); cat("bfi 친화성 n", nrow(b), "\n"); print(round(cor(b), 2))
b2 <- transform(b, A1 = 7 - A1); cat("역채점 전", alpha_cov(cov(b)), " 후", alpha_cov(cov(b2)), "\n")

hr("갈턴: 회귀직선과 제1주성분")
g <- read.delim("datasets/galton/Galton.tsv"); g <- g[g$Gender == "M", ]; f <- g$Father * 2.54; s <- g$Height * 2.54
pc1 <- function(u, w) { v <- eigen(cov(cbind(u, w))); e <- v$vectors[, 1]; c(angle = atan(e[2] / e[1]) * 180 / pi, l1 = v$values[1], l2 = v$values[2], share = v$values[1] / sum(v$values)) }
cat("r", cor(f, s), " 회귀 기울기", cov(f, s) / var(f), "\n"); print(rbind(cm = pc1(f, s), cm_inch = pc1(f, s / 2.54), std = pc1(scale(f), scale(s))))

# ---- 집계 자료 내보내기 ---------------------------------------------------------
lab <- c("흥미 저하", "우울감", "수면", "피로", "식욕", "자책", "집중", "느림·초조", "자해 생각",
         "초조·불안", "걱정 조절", "지나친 걱정", "이완 어려움", "안절부절", "짜증", "두려움")
num <- function(v, k) paste0("[", paste(formatC(v, digits = k, format = "f"), collapse = ","), "]")
cnt <- apply(d[items], 2, function(v) num(table(factor(v, levels = 0:3)), 0))
js <- c("/* 생성 파일: src/R/reliability_check.R 이 만든다. 손으로 고치지 않는다.",
        "   출처: 질병관리청 국민건강영양조사 2024 원시자료(기본 DB)의 집계값. 19세 이상, 16문항 모두 응답. 가중치 없음. */",
        "window.PHQGAD = {", sprintf("  n: %d,", n),
        paste0("  ids: [", paste(sprintf('"%s%d"', c(rep("P", 9), rep("G", 7)), c(1:9, 1:7)), collapse = ","), "],"),
        paste0("  labels: [", paste(sprintf('"%s"', lab), collapse = ","), "],"),
        paste0("  counts: [", paste(cnt, collapse = ","), "],"),
        paste0("  cov: [", paste(apply(C, 1, num, k = 6), collapse = ",\n    "), "],"),
        paste0("  eig: {", paste(sprintf("%s:%s", c("phq", "gad", "all"), sapply(list(phq, gad, items), function(v) num(pca(v)$val, 4))), collapse = ",\n    "), "},"),
        paste0("  shuffled: {", paste(sprintf("%s:%s", c("phq", "gad", "all"), sapply(rnd, num, k = 4)), collapse = ",\n    "), "},"),
        paste0("  polyEig: {", paste(sprintf("%s:%s", c("phq", "gad"), sapply(pol, num, k = 4)), collapse = ",\n    "), "},"),
        paste0("  load: [", paste(apply(pca(items)$L[, 1:2], 1, num, k = 4), collapse = ","), "]"), "};")
writeLines(js, "docs/assets/data/knhanes24-phq-gad.js", useBytes = TRUE)
cat("\n저장: docs/assets/data/knhanes24-phq-gad.js\n")
