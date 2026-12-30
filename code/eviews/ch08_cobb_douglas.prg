' =========================================================================
' كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (EViews 15)
' الفصل الثامن: تقدير دالة إنتاج كوب-دوغلاس واختبار غلة الحجم والبطالة المقنعة
' =========================================================================
wfopen data_ch08_prod.xlsx

' 1. تقدير كوب-دوغلاس دون متغير الزمن (لرصد تحيز إهمال التقدم التقني)
equation eq_cd_notrend.ls log(q) c log(l) log(k)

' 2. تقدير كوب-دوغلاس الكاملة مع متغير الزمن (التقدم التقني TFP)
series t = @trend + 1
equation eq_cd.ls(cov=hac) log(q) c log(l) log(k) t
show eq_cd

' 3. اختبار فرضية ثبات غلة الحجم (H0: alpha + beta = 1)
freeze(tab_rts) eq_cd.wald c(2)+c(3)=1
show tab_rts

' 4. حساب مجموع المرونات ومعدل التقدم التقني السنوي والإنتاجيات الحدية
scalar rts_hat = eq_cd.@coefs(2) + eq_cd.@coefs(3)
scalar tfp_pct = 100 * eq_cd.@coefs(4)
series mp_l = eq_cd.@coefs(2) * (q / l)
series mp_k = eq_cd.@coefs(3) * (q / k)
freeze(gr_mpl) mp_l.line
show gr_mpl
