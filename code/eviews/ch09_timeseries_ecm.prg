' =========================================================================
' كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (EViews 15)
' الفصل التاسع: اختبار جذر الوحدة ADF، التكامل المشترك (EG)، ونموذج ECM وARDL
' =========================================================================
wfopen data_ch09_ts.xlsx
series ln_y = log(y)
series ln_s = log(s)

' 1. اختبار جذر الوحدة ADF عند المستوى والفرق الأول
freeze(adf_y_lvl) ln_y.uroot(adf, trend, info=sic)
freeze(adf_y_d1)  ln_y.uroot(adf, const, dif=1, info=sic)
freeze(adf_s_lvl) ln_s.uroot(adf, trend, info=sic)
freeze(adf_s_d1)  ln_s.uroot(adf, const, dif=1, info=sic)

' 2. اختبار التكامل المشترك المدمج (Engle-Granger) بقيمه الحرجة الصحيحة
group g_coint ln_y ln_s
freeze(tab_eg) g_coint.coint(method=eg, info=sic)
show tab_eg

' 3. معادلة الأجل الطويل وحفظ بواقي التوازن
equation eq_lr.ls ln_y c ln_s
eq_lr.makeresids e_eq
' فحص قاعدة الانحدار الزائف (R2 > DW)
scalar warn_spurious = (eq_lr.@r2 > eq_lr.@dw)

' 4. تقدير نموذج تصحيح الخطأ (ECM)
equation eq_ecm.ls d(ln_y) c d(ln_s) e_eq(-1)
show eq_ecm

' 5. تشخيص بواقي ECM (انعدام الارتباط الذاتي وتجانس التباين)
freeze(ecm_lm)  eq_ecm.auto(2)
freeze(ecm_het) eq_ecm.hettest(type=bpg)

' 6. خيار إضافي: تقدير ARDL التلقائي واختبار الحدود
equation eq_ardl.ardl(deplags=2, reglags=2, ic=aic) ln_y ln_s
freeze(tab_bounds) eq_ardl.bounds
