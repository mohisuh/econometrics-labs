' =========================================================================
' كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (EViews 15)
' الفصل الثاني عشر: التحقق المتقاطع، Lasso/Ridge، ونموذج Binary Logit
' =========================================================================
wfopen data_ch12_targeting.xlsx

' 1. تقسيم البيانات: عينة تدريب (1-350) وعينة اختبار (351-500)
smpl 1 350

' مقارنة OLS الاعتيادي مع Lasso وRidge
equation eq_ols_big.ls gap c inc hhsize emp rent assets
equation eq_lasso.enet(alpha=1, cv=kfold, cvfolds=5) gap c inc hhsize emp rent assets
equation eq_ridge.enet(alpha=0, cv=kfold, cvfolds=5) gap c inc hhsize emp rent assets
show eq_lasso

' فحص التنبؤ خارج العينة على عينة الاختبار (351-500)
smpl 351 500
eq_ols_big.forecast gap_f_ols
eq_lasso.forecast gap_f_lasso
scalar mse_ols_test   = @meansq(gap - gap_f_ols)
scalar mse_lasso_test = @meansq(gap - gap_f_lasso)

' 2. تقدير نموذج الاختيار الثنائي (Binary Logit) للاستهداف الذكي
smpl 1 350
equation eq_logit.binary(d=l) need c inc hhsize emp rent
show eq_logit

' جدول دقة التصنيف والتنبؤ باحتمال الاستحقاق لعينة الاختبار
freeze(tab_class) eq_logit.predict(0.5)
smpl 351 500
eq_logit.forecast prob_need_test
show tab_class
