' =========================================================================
' كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (EViews 15)
' الفصل السابع: تقدير منحنى إنجل واختبار قانون إنجل ودمج البيانات (Pooling)
' =========================================================================
wfopen data_ch07_engel.xlsx

' 1. تقدير منحنى إنجل بأخطاء White الحصينة لعدم التجانس المقطعي
equation eq_engel.ls(cov=white) log(food) c log(inc) log(hhsize) d_rural
show eq_engel

' 2. اختبار قانون إنجل (H0: beta1 = 1 مقابل H1: beta1 < 1)
freeze(tab_engel_wald) eq_engel.wald c(2)=1
show tab_engel_wald

' حفظ المرونة الدخلية المقطعية والفارق الحضري-الريفي الدقيق
scalar b1_cs = eq_engel.@coefs(2)
scalar rural_pct = 100 * (@exp(eq_engel.@coefs(4)) - 1)

' 3. التحقق من تحيز إغفال حجم الأسرة (ln N)
equation eq_no_hhsize.ls(cov=white) log(food) c log(inc) d_rural

' 4. تطبيق طريقة ريتشارد ستون (الدمج مع السلاسل الزمنية)
wfopen data_ch07_ts.xlsx
series log_q_adj = log(q) - b1_cs * log(y)
equation eq_stone.ls(cov=hac) log_q_adj c log(p_rel)
show eq_stone
