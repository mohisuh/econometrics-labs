' =========================================================================
' كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (EViews 15)
' الفصل العاشر: تحليل البيانات الطولية (Pooled, FE, RE)، هوسمان، والأخطاء العنقودية
' =========================================================================
wfopen data_ch10_panel.xlsx
' هيكلة ملف العمل كبيانات طولية مؤرخة (15 جمعية × 10 سنوات)
pagestruct org_id @date(year)

' 1. تقدير نموذج المربعات الصغرى المجمّعة (Pooled OLS)
equation eq_pool.ls sus c end_rev soc_rev

' 2. تقدير نموذج التأثيرات الثابتة (Fixed Effects) واختبار الفروق الفردية
equation eq_fe.ls(cx=f) sus c end_rev soc_rev
freeze(tab_redfe) eq_fe.fixedtest
show tab_redfe

' 3. تقدير نموذج التأثيرات العشوائية (Random Effects) وإجراء اختبار هوسمان
equation eq_re.ls(cx=r) sus c end_rev soc_rev
freeze(tab_hausman) eq_re.hausman
show tab_hausman

' 4. التقدير النهائي المختار (FE) بأخطاء معيارية عنقودية حصينة (White period)
equation eq_fe_cluster.ls(cx=f, cov=perwhite) sus c end_rev soc_rev
show eq_fe_cluster
