%% ========================================================================
% كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (MATLAB R2026b)
% الفصل العاشر: Pooled OLS، التأثيرات الثابتة (FE)، العشوائية (RE)، هوسمان، والأخطاء العنقودية
%% ========================================================================
clear; clc;

T = sortrows(readtable("data_ch10_panel.xlsx"), ["ORG_ID","YEAR"]);
[G, orgs] = findgroups(T.ORG_ID);
N  = numel(orgs);                       % عدد المؤسسات (الوحدات المقطعية)
NT = height(T);                         % إجمالي المشاهدات
Ti = NT / N;                            % عدد السنوات لكل مؤسسة (لوحة متوازنة)

y = T.SUS;
X = [T.END_REV, T.SOC_REV];
K = size(X, 2);

% 1. نموذج المربعات الصغرى المجمّعة (Pooled OLS)
mdl_pool = fitlm(T, "SUS ~ END_REV + SOC_REV");
SSE_pool = mdl_pool.SSE;

% 2. نموذج التأثيرات الثابتة (FE) عبر التحويل الداخلي (Within Transformation)
y_bar = splitapply(@mean, y, G);
y_w   = y - y_bar(G);
X_w   = zeros(NT, K);
X_bar = zeros(N, K);
for j = 1:K
    X_bar(:,j) = splitapply(@mean, X(:,j), G);
    X_w(:,j)   = X(:,j) - X_bar(G, j);
end
b_FE  = X_w \ y_w;
e_FE  = y_w - X_w * b_FE;
SSE_FE = e_FE' * e_FE;
df_FE  = NT - N - K;
s2_u   = SSE_FE / df_FE;                % تباين الخطأ الداخلي sigma_u^2
XtX_w_inv = (X_w' * X_w) \ eye(K);
V_FE  = s2_u * XtX_w_inv;
SE_FE = sqrt(diag(V_FE));

% اختبار F للتأثيرات الثابتة الفائضة (FE مقابل Pooled OLS)
F_red = ((SSE_pool - SSE_FE) / (N - 1)) / s2_u;
p_red = 1 - fcdf(F_red, N - 1, df_FE);
fprintf("اختبار الفروق الفردية (FE مقابل Pooled): F = %.3f | p = %.4f\n", F_red, p_red);

% 3. الأخطاء المعيارية العنقودية الحصينة لـ FE على مستوى المؤسسة (Arellano Cluster SE)
meat_cl = zeros(K, K);
for i = 1:N
    idx = (G == i);
    sc_i = X_w(idx,:)' * e_FE(idx);
    meat_cl = meat_cl + sc_i * sc_i';
end
adj_cl = (N / (N - 1)) * ((NT - 1) / df_FE);
V_cl   = adj_cl * XtX_w_inv * meat_cl * XtX_w_inv;
SE_cl  = sqrt(diag(V_cl));

% 4. نموذج التأثيرات العشوائية (RE - Swamy-Arora GLS)
% المسار أ: مصفوفياً (يعمل في أي ترخيص MATLAB)
X_b = [ones(N,1), X_bar];
b_B = X_b \ y_bar;
e_B = y_bar - X_b * b_B;
s2_B = (e_B' * e_B) / (N - K - 1);
s2_alpha = max(0, s2_B - s2_u / Ti);    % تباين التأثير الفردي sigma_alpha^2
theta = 1 - sqrt(s2_u / (s2_u + Ti * s2_alpha));

y_re = y - theta * y_bar(G);
X_re = [ones(NT,1) * (1 - theta), X - theta * X_bar(G,:)];
b_RE_full = X_re \ y_re;
e_RE = y_re - X_re * b_RE_full;
s2_re = (e_RE' * e_RE) / (NT - K - 1);
V_RE_full = s2_re * ((X_re' * X_re) \ eye(K + 1));
b_RE = b_RE_full(2:end);
V_RE = V_RE_full(2:end, 2:end);
SE_RE = sqrt(diag(V_RE));

% المسار ب (اختياري في R2026b Econometrics Toolbox):
% mdl_re_tb = fitrepanel(T, "SUS ~ END_REV + SOC_REV", "ORG_ID");

% 5. اختبار هوسمان (Hausman Test): H0: RE متسق وأكفأ مقابل H1: FE هو المتسق
diff_b = b_FE - b_RE;
H_stat = diff_b' * ((V_FE - V_RE) \ diff_b);
p_H    = 1 - chi2cdf(max(0, H_stat), K);
fprintf("اختبار هوسمان (Hausman): Chi2(%d) = %.3f | p = %.4f\n\n", K, H_stat, p_H);

% جدول المقارنة الجامع
Res = table(["END_REV";"SOC_REV"], mdl_pool.Coefficients.Estimate(2:end), ...
            b_FE, SE_FE, SE_cl, b_RE, SE_RE, ...
            VariableNames=["المتغير","Pooled","FE","SE_FE","SE_Cluster","RE","SE_RE"]);
disp(Res);
