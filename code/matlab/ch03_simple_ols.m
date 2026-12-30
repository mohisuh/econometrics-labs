%% ========================================================================
% كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (MATLAB R2026b)
% الفصل الثالث: نموذج الانحدار الخطي البسيط (OLS) — مثال الوقف الزراعي (n = 7)
% ========================================================================
clear; clc; close all;

x = [20; 40; 30; 10; 50; 70; 60];
y = [4.5; 6.5; 5.0; 4.0; 7.0; 8.0; 7.0];
% بديل: قراءة البيانات من ملف الإكسل المرافق:
% T_in = readtable("data_ch03_waqf.xlsx"); x = T_in.X; y = T_in.Y;
n = length(y);

%% المسار الأول: بناء OLS مصفوفياً من المبادئ الأولى (نواة MATLAB فقط)
X = [ones(n, 1), x];            % مصفوفة التصميم (عمود الثابت + المتغير x)
b = X \ y;                      % القسمة العكسية (أدق عددياً من inv(X'*X)*X'*y)
yhat = X * b;                   % القيم المقدّرة
e = y - yhat;                   % البواقي
SSE = e' * e;                   % مجموع مربعات البواقي
TSS = sum((y - mean(y)).^2);    % مجموع المربعات الكلي
df = n - size(X, 2);            % درجات الحرية (n - 2 = 5)
s2 = SSE / df;                  % تباين الخطأ المقدّر
s  = sqrt(s2);                  % الخطأ المعياري للانحدار
covB = s2 * ((X' * X) \ eye(2));% مصفوفة التباين والتغاير
SE = sqrt(diag(covB));          % الأخطاء المعيارية للمعاملات
tStat = b ./ SE;                % إحصائيات t
R2 = 1 - SSE / TSS;             % معامل التحديد
adjR2 = 1 - (1 - R2)*(n-1)/df;  % معامل التحديد المعدّل
DW = sum(diff(e).^2) / SSE;     % إحصائية دربن-واتسون

fprintf("=== النتائج المصفوفية (OLS) ===\n");
fprintf("القاطع b0 = %.4f (SE = %.4f, t = %.4f)\n", b(1), SE(1), tStat(1));
fprintf("الميل  b1 = %.4f (SE = %.4f, t = %.4f)\n", b(2), SE(2), tStat(2));
fprintf("R2 = %.4f | Adj-R2 = %.4f | s = %.4f | SSE = %.4f | DW = %.4f\n", ...
        R2, adjR2, s, SSE, DW);
fprintf("التحقق من خصائص OLS: مجموع البواقي = %.2e\n", sum(e));

% التنبؤ النقطي عند X0 = 55
y0_hat = [1, 55] * b;
fprintf("التنبؤ النقطي عند X0 = 55: Y0_hat = %.4f طن/هكتار\n\n", y0_hat);

%% المسار الثاني: الدالة الجاهزة fitlm (Statistics and Machine Learning Toolbox)
T = table(x, y, VariableNames=["X","Y"]);
mdl = fitlm(T, "Y ~ X");
disp(mdl);
y0_fitlm = predict(mdl, table(55, VariableNames="X"));

%% الرسم البياني: خط الانحدار مارّاً بنقطة الوسط (Xbar, Ybar)
figure("Color","w");
scatter(x, y, 70, "filled", "MarkerFaceColor",[0.11 0.25 0.69]); hold on;
xg = linspace(5, 75, 100)';
plot(xg, [ones(100,1), xg]*b, "r-", "LineWidth", 2.2);
plot(mean(x), mean(y), "p", "MarkerSize", 14, "MarkerFaceColor",[0.90 0.32 0], "MarkerEdgeColor","k");
grid on; xlabel("كمية السماد X (كغ/هكتار)"); ylabel("المحصول Y (طن/هكتار)");
legend("المشاهدات الفعلية","خط الانحدار (OLS)","نقطة الوسط الحسابي","Location","northwest");
title("انحدار المحصول على كمية السماد (مثال الوقف الزراعي)");
