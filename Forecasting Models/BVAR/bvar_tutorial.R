library(bvartools)

# load data
data("e1")

# calculate first log differences
e1 <- diff(log(e1))

# reduce number of observations
e1 <- window(e1, end = c(1978, 4))

# rescale data
e1 <- e1 * 100

# plot series
plot(e1)

# produce inputs for estimation - ?
data <- gen_var(e1, p = 2, deterministic = "const")

y <- t(data$data$Y)
x <- t(data$data$Z)


# frequentist estimator ---------------------------------------------------

# calculate estimates
A_freq <- tcrossprod(y, x) %*% solve (tcrossprod(x))

# round estimates and print
round(A_freq, 3)

# calculate sigma
u_freq <- y - A_freq %*% x 
u_sigma_freq <- tcrossprod(u_freq) / (ncol(y) - nrow(x))
round(u_sigma_freq, 2)


# bayesian estimator ------------------------------------------------------

# reset random number generator
set.seed(1234567)

# number of iterations of the Gibbs sampler
iter <- 30000
# number of burn in draws
burnin <- 15000
store <- iter - burnin
# number of observations
tt <- ncol(y) 
# number of endogenous variables
k <- nrow(y)
# number of estimated coefficients
m <- k * nrow(x)


# set priors --------------------------------------------------------------

# vector of prior parameter means
a_mu_prior <- matrix(0, m)
# inverse of the prior covariance matrix (diagnol = 1, except for intercept coefficients = 10)
a_v_i_prior <- diag(1, m)

# prior degrees of freedom
u_sigma_df_prior <- 6 
# prior covariance matrix (diagonal elements of the scale matrix to 1)
u_sigma_scale_prior <- diag(1, k)
# posterior degrees of freedom
u_sigma_df_post <- tt + u_sigma_df_prior

# initial values (used OLS estimates of model)
u_sigma_i <- solve(u_sigma_freq)

# draw containers for posterior draws
draws_a <- matrix(NA, m, store)
draws_sigma <- matrix(NA, k * k, store)


# Run the Gibbs Sampler ---------------------------------------------------

# start Gibbs sampler
for (draw in 1:iter) {
  # draw conditional mean parameters
  a <- post_normal(y, x, u_sigma_i, a_mu_prior, a_v_i_prior)
  
  # draw variance-covariance matrix
  u <- y - matrix(a, k) %*%  x # obtain residuals
  u_sigma_scale_post <- solve(u_sigma_scale_prior + tcrossprod(u))
  u_sigma_i <- matrix(rWishart(1, u_sigma_df_post, u_sigma_scale_post) [,, 1], k)
  u_sigma <- solve(u_sigma_i) # invert sigma_i to obtain sigma
  
  # store draws
  if (draw > burnin) {
    draws_a[, draw - burnin] <- a
    draws_sigma[, draw - burnin] <- u_sigma
  }
}


# Obtain point estimates for the coefficient matrix -----------------------

A <- rowMeans(draws_a) # obtain means for every row
A <- matrix(A, k) # transform mean vector into a matrix
A <- round(A, 3) # round values
dimnames(A) <- list(dimnames(y)[[1]], dimnames(x)[[1]]) # rename matrix dimensions

A

# point estimates for covariance matrix
Sigma <- rowMeans(draws_sigma) # obtain means for every row
Sigma <- matrix(Sigma, k) # transform mean vector into a matrix
Sigma <- round(Sigma, 2) # round values
dimnames(Sigma) <- list(dimnames(y)[[1]], dimnames(y)[[1]]) # rename matrix dimensions

Sigma


# bvar objects ------------------------------------------------------------

bvar_est <- bvar(y = data$data$Y, x = data$data$Z, A = draws_a[1:18,],
                 C = draws_a[19:21, ], Sigma = draws_sigma)
summary(bvar_est)



