%% ========================================================================
% كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (MATLAB R2026b)
% الفصل الأول: استيراد البيانات وفحص جودتها وفق مبدأ غيغو (GIGO)
% أصل المذكرات: أ.د. محمد أنس الزرقا | التحديث والدليل: محمد بن إبراهيم السحيباني
% صناديق العدة المطلوبة: نواة MATLAB الأساسية فقط (يعمل على MATLAB Online Basic).
%% ========================================================================
clear; clc; close all;

% 1. استيراد البيانات ومعاينتها
T = readtable("data_ch01.xlsx");
head(T)                     % عرض أول 8 صفوف
summary(T)                  % إحصاءات وصفية سريعة لكل عمود

% 2. فحص القيم المفقودة (NaN) والقيم الشاذة (Outliers)
nMissing = sum(ismissing(T));
disp("عدد القيم المفقودة في كل عمود:"); disp(nMissing);

idxOutC = isoutlier(T.C, "quartiles");
idxOutY = isoutlier(T.Y, "quartiles");
fprintf("القيم الشاذة المحتملة في C: %d | في Y: %d\n", sum(idxOutC), sum(idxOutY));

% 3. جدول إحصاءات وصفية منسّق + معامل الارتباط المبدئي
vars = [T.Y, T.C];
Desc = table(["Y (الناتج)"; "C (الاستهلاك)"], ...
    mean(vars, "omitnan")', median(vars, "omitnan")', ...
    std(vars, "omitnan")', min(vars)', max(vars)', ...
    VariableNames=["المتغير","المتوسط","الوسيط","الانحراف_المعياري","الأدنى","الأعلى"]);
disp(Desc);

R = corrcoef(T.Y, T.C, "Rows", "complete");
fprintf("معامل الارتباط البسيط r(Y,C) = %.4f\n", R(1,2));

% 4. الرسم البصري (مخطط الانتشار + المسار الزمني في لوحة مجمّعة)
figure("Color","w","Position",[100 100 920 380]);
tiledlayout(1, 2, "TileSpacing","compact");

nexttile;
scatter(T.Y, T.C, 55, "filled", "MarkerFaceColor", [0.11 0.25 0.69]);
hold on;
p = polyfit(T.Y, T.C, 1);   % خط اتجاه خطي مبدئي
yGrid = linspace(min(T.Y), max(T.Y), 100);
plot(yGrid, polyval(p, yGrid), "r-", "LineWidth", 2);
grid on; xlabel("الناتج المحلي الإجمالي (Y)"); ylabel("الاستهلاك الخاص (C)");
title("مخطط الانتشار مع خط الاتجاه المبدئي");

nexttile;
yyaxis left;  plot(T.YEAR, T.Y, "-o", "LineWidth", 1.8); ylabel("Y");
yyaxis right; plot(T.YEAR, T.C, "-s", "LineWidth", 1.8); ylabel("C");
grid on; xlabel("السنة"); title("المسار الزمني للسلسلتين (كشف القفزات)");
exportgraphics(gcf, "fig_ch01_data_check.png", "Resolution", 200);
