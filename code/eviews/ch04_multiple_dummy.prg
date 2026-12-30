' =========================================================================
' كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (EViews 15)
' الفصل الرابع: الانحدار المتعدد، تحيز المتغير المحذوف، اللوغاريتمي، والمتغير الصوري
' =========================================================================
wfopen data_ch04_imports.xlsx

' 1. كشف تحيز المتغير المحذوف (انحدار ناقص مقابل انحدار متعدد كامل)
equation eq_omit_p.ls m c y
equation eq_omit_y.ls m c p
equation eq_full_lin.ls m c y p

' حساب المرونة الدخلية والسعرية من النموذج الخطي عند الوسط الحسابي
scalar elast_y_lin = eq_full_lin.@coefs(2) * (@mean(y) / @mean(m))
scalar elast_p_lin = eq_full_lin.@coefs(3) * (@mean(p) / @mean(m))

' 2. الصيغة اللوغاريتمية المزدوجة (المرونات ثابتة ومباشرة)
equation eq_loglog.ls log(m) c log(y) log(p)

' 3. المتغير الصوري (تأثير القاطع + حساب النسبة المئوية الدقيقة لـ Log-Lin)
series d_pol = (year >= 2018)
equation eq_dummy.ls log(m) c log(y) log(p) d_pol
scalar delta_hat = eq_dummy.@coefs(4)
scalar exact_pct = 100 * (@exp(delta_hat) - 1)

' 4. إدراج حدّ تفاعل (تغيّر القاطع والميل معاً)
equation eq_inter.ls log(m) c log(y) log(p) d_pol d_pol*log(y)
show eq_loglog eq_dummy
