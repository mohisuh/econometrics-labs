' =========================================================================
' كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (EViews 15)
' الفصل السادس: التشخيص الكامل ومعالجة الأخطاء المعيارية الحصينة (White وHAC)
' =========================================================================
wfopen data_ch04_imports.xlsx

' 1. تقدير OLS الاعتيادي
equation eq_ols.ls log(m) c log(y) log(p)

' 2. اختبارات التشخيص الأربعة (التعدد الخطي، عدم التجانس، الارتباط الذاتي، التخصيص)
freeze(tab_vif)   eq_ols.vif
freeze(tab_bpg)   eq_ols.hettest(type=bpg)
freeze(tab_white) eq_ols.hettest(type=white)
freeze(tab_lm)    eq_ols.auto(2)
freeze(tab_reset) eq_ols.reset(1)
show tab_vif tab_bpg tab_lm

' 3. إعادة التقدير بأخطاء White الحصينة (لعدم التجانس)
equation eq_white.ls(cov=white) log(m) c log(y) log(p)

' 4. إعادة التقدير بأخطاء Newey-West HAC الحصينة (للارتباط الذاتي وعدم التجانس)
equation eq_hac.ls(cov=hac) log(m) c log(y) log(p)
show eq_hac

' 5. تطبيق إضافي على البيانات المقطعية للصناديق الوقفية (الشكل القمعي لعدم التجانس):
' wfopen data_ch06_cross.xlsx
' equation eq_waqf_ols.ls opex c assets
' freeze(tab_waqf_bpg) eq_waqf_ols.hettest(type=bpg)
' equation eq_waqf_white.ls(cov=white) opex c assets
