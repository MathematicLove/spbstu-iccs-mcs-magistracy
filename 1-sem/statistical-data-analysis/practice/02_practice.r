### ИДЗ 3

### Если есть ошибки - сделайте pull request !!!!

###################################################### Первая часть

# Генерируем данные: 
sig <- 5
b1 <- 10
b2 <- 2
b3 <- 1
al <- 0.05

x <- round(rnorm(100, 5, 1), digits=2)
y <- b1 + b2*x + b3*x^2 + rnorm(100, 0, sig)
dat <- data.frame(Y=y, X=x)
# количество наблюдений
n <- dim(dat)[1]

print(dat)

# визуализация
plot(dat$X, dat$Y, xlab="z", ylab="Y", main="Regression")

# 1) Линейная модель
# Метод 1: Вручную строим
# byrow=True - запись по рядам
XM <- matrix(c(array(1, dim=n), dat$X), nrow=2, byrow=T)
print(XM[, c(1:10)])

# Оценка: \hat{beta} = (XX^T)^-1 XY
YM <- as.matrix(dat$Y)
S <- XM%*%t(XM)
# solve - обратная матрица
S1 <- solve(S)

# %*% - матричное умножение как @ в numpy
bhat <- S1%*%XM%*%YM
print(bhat)

mx <- min(dat$X)
Mx <- max(dat$X)
x <- c(mx, Mx)
y <- bhat[1] + bhat[2] * x
points(x, y, "l", col="red", lwd=2)

# Метод 2
# lm() - линейная модель
# Получили тоже самое
ql <- lm(Y~X, data=dat)
print(ql$"coefficients")
ql.s <- summary(ql)
ql.a <- anova(ql)
ql.i <- confint(ql)

# Информация о параметрах (средне квадрат. откл.)
print(ql.s)
# Дисперсионный анализ (результат проверки гипотезы, значение статистики, сумма квадратов, ср.сумма.квадратов, SSe, \line{SSe})
print(ql.a)
# Частные дов. интервалы для параметров модели 
print(ql.i)

# Остатки
res <- YM - t(XM)%*%bhat
SSE <- sum(res^2)
dfe <- n - length(bhat)
# SSE с чертой (несмещенная оценка)
MSSE <- SSE / dfe
print(MSSE)
# Получаем тоже самое
# ql.s$sigma^2

# cov.unscaled из summary - матрица оценок B которая в лекциях была (B - матрица S1)
# S1 - матрица ковариации коэффициентов
print(ql.s$cov.unscaled)
# В 1 пункте - выводим параметры

### 2) Квадратичная (полиномиальная модель)

XM <- matrix(c(array(1, dim=n), dat$X, dat$X^2), nrow=3, byrow=T)

YM <- as.matrix(dat$Y)
S <- XM%*%t(XM)
# solve - обратная матрица
S1 <- solve(S)

# %*% - матричное умножение как @ в numpy
bhat <- S1%*%XM%*%YM
print(bhat)

mx <- min(dat$X)
Mx <- max(dat$X)

x <- mx + c(1:1000) / 1000 * (Mx - mx)
y <- bhat[1] + bhat[2] * x + bhat[3] * x^2
points(x, y, "l", col="blue", lwd=2)

#### Анализ остатков (нормальность остатков) (только для квадратичной делаем)
res <- YM - t(XM)%*%bhat
SSE <- sum(res^2)
dfe <- n - length(bhat)
# SSE с чертой (несмещенная оценка)
MSSE <- SSE / dfe
# MSSE - оценка s^2 (несмещенная оценка дисперсии)
s2 <- MSSE
s1 <- sqrt(MSSE)

# 3) остатки
## Считаем что остатки независимы, проведем критерий на нормальность 
## H_0: e~N(0, sig^2), sig > 0

h <- hist(res, probability=TRUE, ylim=c(0, 0.08))
x <- -20 + c(0:1000) / 1000 * 40
y <- dnorm(x, 0, 5)
y1 <- dnorm(x, 0, s1)
points(x, y, "l", col="red")
points(x, y1, "l", col="blue")

# Метод lm() делает то же самое что и код ниже*
qs <- lm(Y~I(X) + I(X^2), data=dat)
qs.s <- summary(qs)
qs.a <- anova(qs)
qs.i <- confint(qs)

print(qs.s)
print(qs.a)
print(qs.i)

# * - вручную:
# Визуально нормально, но
# Проверяем с помощью хи-квадрат !
h$counts
brk <- h$breaks
lb <- length(brk)
brk <- brk[-c(2, 3, (lb-1), (lb-2))]
h <- hist(res, breaks=brk, plot=F)
lb <- length(brk)
brk[1] <- -Inf
brk[lb] <- Inf
nu <- h$counts

csq.f <- function(x) {
    # 0 т.к. среднее = 0
    p <- pnorm(brk[2:lb], 0, x) - pnorm(brk[1:lb - 1], 0, x)
    np <- n * p
    sum((nu - np)^2 / np)
}

# nlm() - минимизация
# Обязательно строим таблицу !!! 
q <- nlm(csq.f, s1)
X2 <- q$minimum
print(X2)

xal <- pchisq(al, lb - 3,lower.tail=F)
pval <- pchisq(X2, lb - 3)
stilde <- q$estimate
# Нижние и верхние границы
lw <- c(brk[1:lb - 1])
up <- c(brk[2:lb])
# Вероятности 
pr <- pnorm(brk[2:lb], 0, stilde) - pnorm(brk[1:lb - 1], 0, stilde)
ex <- n * pr
res1 <- (nu - ex) / sqrt(ex)
res2 <- res1^2
X22 <- sum(res2)

# Таблица (сумма квадратов последнего столбца = X2)
err.t <- data.frame(lw=lw, up=up, counts=nu, exp=ex, res=res1, res2=res2)
err.t

### Проверка гипотезы
xal <- qchisq(al, lb - 3, lower.tail=F)
print(xal)
pval <- pchisq(X2, lb - 3, lower.tail=F)
# pval > 0.05 - гипотезу принимаем иначе отв.
print(pval)

### Проверяем только с Хи-квадрат !

# 4) Довер. интервалы: 
# автоматически:
qs.i <- confint(qs, level=1-al)
qs.ij <- confint(qs, level=1-al/2)

# вручную: 
# считаем ковариационную матрицу, с использованием объекта qs
V <- s2 * S1

# или так: получаем тоже самое 
qs.s$cov.unscaled * qs.s$sigma^2 

# ДИ: frac{hat{beta_i} - beta_i}{sqrt(v[i])} ~ S_{n-3} => x_alpha = S^-1_{n-3} (1 - alpha/2); hat{beta_i} +- d; d = x_alpha * sqrt(v_i)
v <- diag(V)
tal <- qt(1 - al/2, n - 3)
d <- tal * sqrt(v)
# приращение
d <- d[-1]

# нижняя граница
lwb <- as.vector(bhat)[2:3] - d 
# верхняя
upd <- as.vector(bhat)[2:3] + d 

# Сам дов. интервал (такой же как в qs.i)
t.int <- data.frame(par=c("scale", "square"), lw=lwb, up=upd)
v <- diag(V)
tal <- qt(1 - al/4, n - 3)
d <- tal * sqrt(v)
# приращение
d <- d[-1]
wb <- as.vector(bhat)[2:3] - d 
# верхняя
upd <- as.vector(bhat)[2:3] + d 
t2int <- data.frame(lwj.B=lwb, upj.B=upd)
t.int <- cbind(t.int, t2int)
lwb <- as.vector(bhat)[2:3] - d 
upd <- as.vector(bhat)[2:3] + d
t3int <- data.frame(lwj.S=lwb, upj.S=upd)
t.int <- cbind(t.int, t3int)

# continue (after commit "added tasks")
# Метод Шеффе (((hat{psi} - psi)^T*B(...) / 2) / ...)  
xal <- qf(1-al, 2, n-3)
d <- sqrt(xal) * sqrt(v)

# По Бонферрони дов. интервал:
##########################################################################################################################################
## let * = (hat(beta_1) - beta_1; hat(beta_2) - beta_2)^T * hat(Гамма_{beta_1, beta_2})^-1 (hat(beta_1) - beta_1; hat(beta_2) - beta_2) ##
##########################################################################################################################################

# (hat(beta_1) - beta_1; hat(beta_2) - beta_2)^T hat(Гамма_{beta_1, beta_2})^-1 (hat(beta_1) - beta_1; hat(beta_2) - beta_2) ~ 2 F_{2, n-3}
# ,где:
# hat(Гамма_{beta_1, beta_2})^-1 = (s^2 B)^-1 = s^-2 B^-1

# x_alpha = F^-1_{2, n-3} (1-alpha)
# P(*/2 <= x_alpha) = (hat(beta) - beta)^T B^-1 (hat(beta) - beta) <= 2s^2 * x_alpha

C <- matrix(c(0, 1, 0, 0, 0, 1), nrow=3)
psihat <- t(C) %*% bhat
Bpsi <- t(C) %*% S1 %*% C
Bpsi1 <- solve(Bpsi)

xal <- qf(1 - al, 2, n - 3)
# Нормированная B_psi
Bpsi1n <- Bpsi1 / 2 / xal / s2

# 5) ANOVA (йоу йоу anova)
qs <- lm(Y~I(X) + I(X^2), data=dat)
ql <- lm(Y~X, data=dat)
qn <- lm(Y~1, data=dat)

# H0: beta3 = 0 (линейность)
# anova(qs) # <- это не то что нам надо ! т.к это последовательная проверка. А у нас правило - что все проверки в общих предположениях
# гипотетическая модель
a1 <- anova(ql, qs)
# H0: beta3 = 0, beta2 = 0
a2 <- anova(qn, qs)

#### 
mod <- c("Linear", "No effect", "Polynom")
H0 <- c("beta3=0", "beta3=beta2=0", NA)
# a1.res = a2.res  так как обра связаны с альтернативой 
DF <- c(a1$Df[2], a2$Df[2], a1$Res.Df[2])
SS <- c(a1$"Sum of Sq"[2], a2$"Sum of Sq"[2], a1$RSS[2])
SSM <- SS/DF

##### ТАК ДОЛЖНА ВЫГЛЯДИТЬ ТАБЛИЦА АНОВА !!!!
# -----------------------------------------------------
# модель / H0 / DF / SS / \hat{SS} / F / Xal / P-value 

FST <- c(a1$"F"[2], a2$"F"[2], NA)
# Fisher-Snedecor
XAL <- c(qf(al, DF[1], DF[3], lower.tail=F), qf(al, DF[2], DF[3], lower.tail=F), NA)
PVal <- c(a1$"Pr(>F)"[2], a2$"Pr(>F)"[2], NA)
# Итоговая таблица
TST.TAB <- data.frame(Mod=mod, H0=H0, DF=DF, SS=SS, SSM=SSM, FST=FST, XAL=XAL, PVal=PVal)
print(TST.TAB)

# Что б убедиться (необзятально)
FST <- SSM[1:2] / SSM[3]
FST2 <- t(psihat) %*% Bpsi1 %*% psihat / 2 / s2
print(FST2)

##### 6) INfCriteria 
# Акайке акайкевич
aic <- AIC(qs, ql, qn)$AIC
# Байесовский
bic <- BIC(qs, ql, qn)$BIC

# Строим таблицу
SELECT.INF <- data.frame(Mod=mod[c(3, 1, 2)], AIC=aic, BIC=bic)
SELECT.INF

# Выбираем то - что меньше по критериям


###################################################### Вторая часть
n < 100
al <- 0.05
l1 <- 2
s1 <- 1
l2 <- 4
s2 <- 1 
s3 <- 0.1
sig <- 1
mu <- 10

a1 <- rnorm(l1 - 1, 0, s1)
a2 <- rnorm(l2 - 1, 0, s2)
a12 <- matrix(rnorm((l1 - 1) * (l2 - 1), 0, s3), nrow=(l1 - 1), ncol=(l2 - 1))
a1 <- c(0, a1) # main effect A
a2 <- c(0, a2)
a12 <- cbind(as.matrix(array(0, dim=(l1 - 1))), a12)
a12 <- rbind(t(as.matrix(array(0, dim=l2))), a12)

# 
z1 <- sample(c(1:l1), n, replace=TRUE)
z2 <- sample(c(1:l2), n, replace=TRUE)
Y <- mu + a1[z1] + a2[z2] + rnorm(n, 0, sig)

for (i in 1:n) {
    Y[i] <- Y[i] + a12[z1[i], z2[i]]
}

dat <- data.frame(Y=Y, z1=z1, z2=z2)
q <- lm(Y~z2, data=dat)

# Обязательно переводим в факторы
dat$z1.f <- as.factor(dat$z1)
dat$z2.f <- as.factor(dat$z2)
qa <- lm(Y~z2.f, data=dat)
plot(dat$z2, dat$Y, main="AOV vs. Regression", ylab="z2")

qc <- q$coefficients
x1 <- c(min(dat$z2), max(dat$z2))
y1 <- qc[1] + qc[2] * x1
points(x1, y1, "l", col="red", lwd=2)

qac <- coefficients(qa)
x2 <- sort(unique(dat$z2))
y2 <- qac[1] + c(0, qac[2:4])
points(x2, y2, "l", col="blue", lwd=2)
points(x2, y2, col="blue", pch=19, cex=1.5)

# гипотеза монотонности eta_1 < eta_2 < ... < eta_4 (если возрастает, если убывает то знаки меняются)
qa.i <- confint(qa)

# eta_1 > eta_2 > ... > eta_4

# eta_2 - eta < 0 | alpha_2 < 0
# eta_3 - eta_2 < 0 | alpha_3 - alpha_2 < 0
# eta_4 - eta_3 < 0 | alpha_4 - alpha_3 < 0

# C^T (mu, alpha_2, alpha_3, alpha_4)
# C^T = (0100, 0-110, 00-11) => (000, 1-10, 01-1, 001)

C <- matrix(c(0, 1, 0, 0, 0, -1, 1, 0, 0, 0, -1, 1), nrow=4, ncol=3)
qac.m <- as.matrix(qac)
psihat <- t(C) %*% qac.m
# убывание никак не получим
# print(psihat)

qa.s <- summary(qa)
# Матрица ковариации
V <- t(C) %*%( qa.s$cov.unscaled*qa.s$sigma^2) %*% C
# По бонферрони нужны только диаганальные элементы
# Берем левосторонные (в завис. от того убывает или возростает)
mse <- sqrt(diag(V))
xal <- qt(al/6, 96, lower.tail=FALSE)
lw <- array(-Inf, dim=3)
up <- psihat + xal * mse

CI.tab <- data.frame(Contrast=paste0("psi", c(1:3)), Lower=lw, Upper=up)
# Не подвердилась (как и ожидали)

## 2-ух факторнный анализ
qa2 <- lm(Y~z1.f*z2.f, data=dat)
cf <- qa2$coefficients
int <- cf[1]
a1hat <- c(0, cf[2])
a2hat <- c(0, cf[3:5])

# должна быть матрица
# a12 <- matrix(0, nrow=2, ncol=2)
a12hat <- matrix(0, nrow=2, ncol=4)
a12hat[2, 2:4] <- cf[6:8]
etahat <- matrix(nrow=2, ncol=4)
for (i in 1:2) {
    for (j in 1:4) {
        etahat[i, j] <- int + a1hat[i] + a2hat[j] + a12hat[i, j]
    }
}
# Это среднии
print(etahat)

# z2 - откладываем по оси Ox; Y - по Oy; z1 - цвет
ylm <- c(min(etahat), max(etahat))
x3 <- c(1:4)
y3 <- etahat[1,]
# Визуально если не пересикаются то аддитивная (A+B) но это визуально!
plot(x3, y3, "l", lwd=2, col="red", ylim=ylm)
points(x3, y3, col="red", pch=19, cex=3)
y3 <- etahat[2,]
points(x3, y3, "l", col="blue", lwd=3, ylim=ylm) 
points(x3, y3, col="blue", pch=19, cex=3)
legend("topleft", legend=c("z1=1", "z1=2"), col=c("red", "blue"), lwd=4, cex=1)

##### Остатки
res <- qa2$residuals
x4 <- -3 + c(0:1000) / 1000 * 6
y4 <- dnorm(x4, 0, sqrt(s2))
hist(res, probability=TRUE, breaks=6, ylim=c(0, max(y4)))
qa2.s <- summary(qa2)
s2 <- qa2.s$sigma^2
# строим нормальное
points(x4, y4, "l", col="red", lwd=2)

####### ANOVA
# всего 5 моделей:
qa2 <- lm(Y~z1.f*z2.f, data=dat)
qa2.a <- lm(Y~z1.f+z2.f, data=dat)
qa2.1 <- lm(Y~z1.f, data=dat)
qa2.2 <- lm(Y~z2.f, data=dat)
qa2.n <- lm(Y~1, data=dat)

h.a <- anova(qa2.a, qa2)
h.2 <- anova(qa2.1, qa2)
h.1 <- anova(qa2.2, qa2)
h.n <- anova(qa2.n, qa2)

#  НЕ ЗАБЫВАЕМ В ОТЧЕТЕ ЯВНО УКАЗЫВАТЬ ГИПОТЕЗУ
mod <- c("Additive", "No effect z1", "No effect z2", "No effects", "Saturated")
H0 <- c("alpha12=0", "alpha12=alpha1=0", "alpha12=alpha=2=0", "alpha12=alpha1=alpha2=0", NA)
# h1 - отсутствие влияния фактора 1 
DF <- c(h.a$Df[2], h.1$Df[2], h.2$Df[2], h.n$Df[2], h.a$Res.Df[2])
SS <- c(h.a$"Sum of Sq"[2], h.1$"Sum of Sq"[2], h.2$"Sum of Sq"[2], h.n$"Sum of Sq"[2], h.a$RSS[2])
SSM <- SS/DF
FST <- c(h.a$"F"[2], h.1$"F"[2], h.2$"F"[2], h.n$"F"[2], NA)
XAL <- c(qf(al, DF[1], DF[5], lower.tail=F), qf(al, DF[2], DF[5], lower.tail=F), qf(al, DF[3], DF[5], lower.tail=F), qf(al, DF[4], DF[5], lower.tail=F), NA)
PV <- c(h.a$"Pr(>F)"[2], h.1$"Pr(>F)"[2], h.2$"Pr(>F)"[2], h.n$"Pr(>F)"[2], NA)
TST.TAB <- data.frame(Mod=mod, H0=H0, DF=DF, SS=SS, SSM=SSM, FST=FST, XAL=XAL, PV=PV)
# Итоговая таблица. Смотрим по ней 
print(TST.TAB)

####### AIC, BIC  (InfCr)
aic <- AIC(qa2, qa2.a, qa2.1, qa2.2, qa2.n)$AIC
bic <- BIC(qa2, qa2.a, qa2.1, qa2.2, qa2.n)$BIC
SELECT.INF <- data.frame(Mod=mod[c(5, c(1:4))], AIC=aic, BIC=bic)
SELECT.INF[SELECT.INF$AIC==min(SELECT.INF$AIC)|SELECT.INF$BIC==min(SELECT.INF$BIC),]

### Гипотеза об отстутсвии взаимодействия приняты.