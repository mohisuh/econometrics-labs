' =========================================================================
' كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (EViews 15)
' الفصل الثالث: تقدير نموذج الانحدار الخطي البسيط — مثال الوقف الزراعي (n = 7)
' =========================================================================
wfcreate(wf=wf_ch03) u 7
series x
series y
x.fill 20, 40, 30, 10, 50, 70, 60
y.fill 4.5, 6.5, 5.0, 4.0, 7.0, 8.0, 7.0

' بديل: يمكن قراءة البيانات مباشرةً من ملف الإكسل المرافق بإزالة علامة التعليق:
' wfopen data_ch03_waqf.xlsx

' تقدير المعادلة بطريقة المربعات الصغرى العادية (OLS)
equation eq_waqf.ls y c x
show eq_waqf

' استخراج البواقي والقيم المقدّرة والتحقق من خصائص OLS
eq_waqf.makeresids e_hat
eq_waqf.fit y_hat
scalar sum_resid = @sum(e_hat)
scalar reg_se = eq_waqf.@se

' عرض رسم القيم الفعلية والمقدّرة والبواقي
freeze(gr_afr) eq_waqf.resids
show gr_afr

' التنبؤ النقطي عند X0 = 55 كغ/هكتار
pagestruct(end=8)
smpl 8 8
x = 55
eq_waqf.forecast(f=actual) y_f y_se
smpl 1 8
show x y y_f y_se
