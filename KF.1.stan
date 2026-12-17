// 文件名: KF.stan
// 描述: Kalman Filter 动态学习率模型 - 全装甲稳定版 (维度对齐 + 并行计算 + 数值截断)

functions {
  real partial_sum(array[] int seq_subj, int start, int end,
                   int nTrials,
                   array[,] int choice,
                   array[,] int reward,
                   vector m0,
                   vector tau,
                   vector omega,
                   vector v) {
    real pt_lp = 0.0;
    int slice_len = end - start + 1;
    
    for (i in 1:slice_len) {
      int s = seq_subj[i]; 
      real w = omega[s];   // 初始不确定性
      real m = m0[s];      // 初始信念
      
      for (t in 1:nTrials) {
        int y = (choice[t, s] == 1);
        
        // ★ 保护 1: 信念截断，防止 tau * m 导致 logit 空间爆炸
        real safe_m = fmax(fmin(m, 15.0), -15.0);
        real eta = tau[s] * safe_m;
        
        pt_lp += bernoulli_logit_lpmf(y | eta);
        
        // 状态更新
        real p = inv_logit(m);
        real delta_m = reward[t, s] - p;
        
        // ★ 保护 2: 分母防 0 保护
        real a = (w + v[s]) / (w + v[s] + omega[s] + 1e-8);
        
        m = m + a * delta_m;
        // ★ 保护 3: 递归信念截断，防止在 120 试次中累积过大
        m = fmax(fmin(m, 20.0), -20.0);
        
        w = (1 - a) * (w + v[s]);
        // ★ 保护 4: 不确定性上限保护，防止数值下溢或上溢
        w = fmin(w, 50.0);
      }
    }
    return pt_lp;
  }
}

data {
  int<lower=1> nSubjects;
  int<lower=1> nTrials;
  array[nTrials, nSubjects] int<lower=0, upper=1> choice;
  array[nTrials, nSubjects] int<lower=0, upper=1> reward;
  array[1, nSubjects] real<lower=0, upper=1> mean_p; 
}

transformed data {
  vector[nSubjects] m0;  
  array[nSubjects] int seq_subj; 
  for (s in 1:nSubjects) {
    m0[s] = logit(mean_p[1, s]);
    seq_subj[s] = s;
  }
}

parameters {
  real tau_mu_raw; real<lower=0> tau_sd_raw; vector[nSubjects] tau_raw;
  real omega_mu_raw; real<lower=0> omega_sd_raw; vector[nSubjects] omega_raw;
  real v_mu_raw; real<lower=0> v_sd_raw; vector[nSubjects] v_raw;
}

transformed parameters {
  vector<lower=0, upper=3>[nSubjects] tau;
  vector<lower=0, upper=20>[nSubjects] omega;
  vector<lower=0, upper=10>[nSubjects] v;

  for (s in 1:nSubjects) {
    tau[s]   = 3 * Phi_approx(tau_mu_raw + tau_sd_raw * tau_raw[s]);
    omega[s] = 20 * Phi_approx(omega_mu_raw + omega_sd_raw * omega_raw[s]);
    v[s]     = 10 * Phi_approx(v_mu_raw + v_sd_raw * v_raw[s]);
  }
}

model {
  // ★ 优化先验: 使用 Normal(0, 1) 替换厚尾的 Cauchy，提高恢复稳定性
  tau_mu_raw    ~ normal(0, 1);
  tau_sd_raw    ~ normal(0, 1);
  tau_raw       ~ normal(0, 1);

  omega_mu_raw  ~ normal(0, 1);
  omega_sd_raw  ~ normal(0, 1);
  omega_raw     ~ normal(0, 1);
  
  v_mu_raw      ~ normal(0, 1);
  v_sd_raw      ~ normal(0, 1);
  v_raw         ~ normal(0, 1);

  target += reduce_sum(partial_sum, seq_subj, 1, nTrials, choice, reward, m0, tau, omega, v);
}

generated quantities {
  real<lower=0, upper=3> tau_mu = 3 * Phi_approx(tau_mu_raw);
  real<lower=0, upper=20> omega_mu = 20 * Phi_approx(omega_mu_raw);
  real<lower=0, upper=10> v_mu = 10 * Phi_approx(v_mu_raw);

  array[nTrials, nSubjects] real log_lik;

  for (s in 1:nSubjects) {
    real m = m0[s]; real w = omega[s];
    for (t in 1:nTrials) {
      real safe_m = fmax(fmin(m, 15.0), -15.0);
      log_lik[t, s] = bernoulli_logit_lpmf(choice[t, s] | tau[s] * safe_m);
      
      real p = inv_logit(m);
      real a = (w + v[s]) / (w + v[s] + omega[s] + 1e-8);
      m = m + a * (reward[t, s] - p);
      m = fmax(fmin(m, 20.0), -20.0);
      w = (1 - a) * (w + v[s]);
      w = fmin(w, 50.0);
    }
  }
}