' =========================================================================
' كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (EViews 15)
' الفصل الثاني (تطبيق إثرائي): نظرية النهاية المركزية وفخ الارتباط دون سببية
' =========================================================================
wfcreate(wf=wf_ch02) u 1000
rndseed 2026

' (أ) ولادة التوزيع الطبيعي من جمع 15 سبباً صغيراً مستقلاً (توزيع منتظم غير طبيعي)
series u_1 = @runif(-1, 1)
series u_sum = 0
for !k = 1 to 15
    u_sum = u_sum + @runif(-1, 1)
next
series u_norm = u_sum / @stdev(u_sum)
freeze(gr_u1) u_1.hist
freeze(gr_unorm) u_norm.hist
show gr_unorm

' (ب) الارتباط لا يعني السببية: الأثر المباشر X -> Y يساوي صفراً، لكن Z يؤثر فيهما معاً
smpl 1 100
series z = nrnd
series x = 12 + 3.8 * z + 2.0 * nrnd
series y = 50 + 14.0 * z + 6.0 * nrnd
group g_spurious x y
freeze(tab_sp_corr) g_spurious.cor
equation eq_spurious.ls y c x
show eq_spurious
