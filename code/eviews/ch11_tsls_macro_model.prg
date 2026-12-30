' =========================================================================
' كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (EViews 15)
' الفصل الحادي عشر: (أ) مقارنة OLS بـ 2SLS، و(ب) حل النموذج الكلي الرباعي
' =========================================================================

' === الجزء (أ): تقدير دالة الاستهلاك على البيانات السنوية (كشف تحيز هافلمو) ===
wfopen data_ch11_macro.xlsx
series yd = y - tax
equation eq_ols_c.ls cons c yd
equation eq_2sls_c.tsls cons c yd @ c inv gov
scalar mult_ols  = 1 / (1 - eq_ols_c.@coefs(2)  * (1 - 0.15))
scalar mult_2sls = 1 / (1 - eq_2sls_c.@coefs(2) * (1 - 0.15))
show eq_ols_c eq_2sls_c

' === الجزء (ب): محاكاة النموذج الكلي الرباعي وحساب المضاعفات الحركية (6 سنوات) ===
wfcreate(wf=wf_macro) u 7
' المشاهدة 1 هي سنة الأساس السابقة (Y0 = 100)، والمشاهدات 2..7 هي السنوات 1..6
series g = 20
series t0 = 0
series y = 100
series c_priv = 86.1818
series inv = 12
series tax = 23.6364

model mod_macro
mod_macro.append c_priv = 20 + 0.7 * (y - tax)
mod_macro.append inv = 2 + 0.1 * y(-1)
mod_macro.append tax = t0 + 0.2 * y
mod_macro.append y = c_priv + inv + g

' 1. حل المسار الأساسي (Baseline: G=20, T0=0)
smpl 2 7
mod_macro.solve(s=d, d=d)

' 2. سيناريو 1: زيادة الإنفاق بوحدة واحدة (dG = +1)
mod_macro.scenario "Scenario 1"
mod_macro.override g
series g_1 = 21
mod_macro.solve(s=d, d=d)

' 3. سيناريو 2: سياسة مالية متوازنة (dG = +1 و dT0 = +1)
mod_macro.scenario(n) "Balanced"
mod_macro.override g t0
series g_2 = 21
series t0_2 = 1
mod_macro.solve(s=d, d=d)

' حساب المضاعفات الحركية وتغير عجز الموازنة
series dy_g     = y_1 - y_0
series ddef_g   = (g_1 - tax_1) - (g - tax_0)
series dy_bal   = y_2 - y_0
series ddef_bal = (g_2 - tax_2) - (g - tax_0)
group g_mult dy_g ddef_g dy_bal ddef_bal
show g_mult
freeze(gr_mult) dy_g.line
