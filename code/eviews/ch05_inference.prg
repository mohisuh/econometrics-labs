' =========================================================================
' كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (EViews 15)
' الفصل الخامس: الاختبارات الإحصائية، فترات الثقة، واختبار ادّعاء السماد (X0 = 55)
' =========================================================================
wfcreate(wf=wf_ch05) u 7
series x
series y
x.fill 20, 40, 30, 10, 50, 70, 60
y.fill 4.5, 6.5, 5.0, 4.0, 7.0, 8.0, 7.0

equation eq_waqf.ls y c x

' 1. استخراج فترات الثقة 90% و95% و99% للمعاملات
freeze(tab_ci) eq_waqf.cinterval(0.90, 0.95, 0.99)
show tab_ci

' 2. اختبار Wald لفرضية أن أثر السماد يساوي 0.08
freeze(tab_wald) eq_waqf.wald c(2)=0.08
show tab_wald

' 3. مقارنة خطأ التنبؤ للمتوسط (ادّعاء شركة السماد) مقابل الإفرادي (قطعة وقفية واحدة) عند X0 = 55
scalar x0 = 55
scalar n_obs = eq_waqf.@regobs
scalar df = n_obs - 2
scalar s2 = eq_waqf.@se^2
scalar xbar = @mean(x)
scalar sxx = @sumsq(x - xbar)
scalar y0_hat = eq_waqf.@coefs(1) + eq_waqf.@coefs(2) * x0
scalar se_mean = @sqrt(s2 * (1/n_obs + (x0 - xbar)^2 / sxx))
scalar se_ind  = @sqrt(s2 * (1 + 1/n_obs + (x0 - xbar)^2 / sxx))

' اختبار الادّعاء بأن المحصول = 7.5 طن (اختبار جانب واحد 5%، الحرجة t = 2.015)
scalar t_mean = (y0_hat - 7.5) / se_mean
scalar t_ind  = (y0_hat - 7.5) / se_ind
scalar t_crit_95 = @qtdist(0.975, df)
scalar ci_mean_lo = y0_hat - t_crit_95 * se_mean
scalar ci_mean_hi = y0_hat + t_crit_95 * se_mean
scalar pi_ind_lo  = y0_hat - t_crit_95 * se_ind
scalar pi_ind_hi  = y0_hat + t_crit_95 * se_ind
