%% ========================================================================
% كتاب الاقتصاد القياسي — الدليل البرمجي المرافق (MATLAB R2026b)
% الفصل الحادي عشر: (أ) 2SLS مقابل OLS، و(ب) المضاعفات الحركية للنموذج الرباعي
% صناديق العدة المطلوبة: نواة MATLAB الأساسية فقط!
%% ========================================================================
clear; clc; close all;

%% === الجزء (أ): تقدير دالة الاستهلاك بـ OLS و 2SLS (كشف تحيز هافلمو) ===
Tm = readtable("data_ch11_macro.xlsx");
n  = height(Tm);
Yd = Tm.Y - Tm.TAX;
C  = Tm.CONS;
X  = [ones(n,1), Yd];                   % مصفوفة المتغيرات (تحوي المتغير الداخلي Yd)
Z  = [ones(n,1), Tm.INV, Tm.GOV];       % مصفوفة الأدوات الخارجية (مع الثابت)

% 1. OLS المباشر (متحيز بتحيز هافلمو نحو الأعلى)
b_ols = X \ C;
e_ols = C - X * b_ols;
se_ols = sqrt(diag((e_ols'*e_ols)/(n-2) * ((X'*X)\eye(2))));

% 2. 2SLS (المرحلة الأولى ثم الثانية مع SE الصحيحة باستخدام X الأصلية!)
X_hat  = Z * (Z \ X);                   % إسقاط X على فضاء الأدوات Z
b_2sls = X_hat \ C;
e_2sls = C - X * b_2sls;                % تنبيه حاسم: نستخدم X الأصلية لا X_hat!
s2_2   = (e_2sls' * e_2sls) / (n - 2);
se_2sls = sqrt(diag(s2_2 * ((X_hat' * X_hat) \ eye(2))));
fprintf("=== مقارنة تقدير الميل الحدي للاستهلاك (الحقيقي = 0.7200) ===\n");
fprintf("OLS:  b = %.4f (SE = %.4f) | 2SLS: b = %.4f (SE = %.4f)\n\n", ...
        b_ols(2), se_ols(2), b_2sls(2), se_2sls(2));

%% === الجزء (ب): حل النموذج الكلي الرباعي والمضاعفات الحركية عبر 6 سنوات ===
% المعادلات: C = 20 + 0.7*(Y - T),  I = 2 + 0.1*Y_{t-1},  T = T0 + 0.2*Y,  Y = C + I + G
G0 = 20; Y0 = 100;
k_impact = 1 / (1 - 0.7 * 0.8);           % مضاعف الأثر الفوري = 1 / 0.44 = 2.2727
Y_base   = (20 + (2 + 0.1*Y0) + G0) * k_impact;  % 118.1818
Def_base = G0 - 0.2 * Y_base;                    % -3.6364

yrs = (1:6)';
[dY_G, dDef_G]     = sim_policy(1, 0, G0, Y0, k_impact, Y_base, Def_base, 6);
[dY_Bal, dDef_Bal] = sim_policy(1, 1, G0, Y0, k_impact, Y_base, Def_base, 6);

MultTab = table(yrs, dY_G, dDef_G, dY_Bal, dDef_Bal, ...
    VariableNames=["السنة","مضاعف_G_على_Y","تغير_العجز_G","سياسة_متوازنة_Y","تغير_العجز_متوازن"]);
disp(MultTab);

figure("Color","w");
plot(yrs, dY_G,   "-o", "LineWidth", 2.2, "Color", [0.11 0.25 0.69]); hold on;
plot(yrs, dY_Bal, "-s", "LineWidth", 2.2, "Color", [0.18 0.49 0.20]);
plot(yrs, dDef_G, "--^","LineWidth", 1.8, "Color", [0.90 0.32 0]);
yline(0, ":k"); grid on;
xlabel("السنة بعد تغير السياسة"); ylabel("التغير عن مسار الأساس");
legend("زيادة الإنفاق (ΔG=+1) على ΔY","سياسة متوازنة (ΔG=+1, ΔT0=+1) على ΔY","تغير العجز (ΔG=+1)","Location","east");
title("المسار الحركي للمضاعفات وتغير العجز عبر 6 سنوات");

% دالة مساعدة محلية لحساب المسار الحركي للنموذج الرباعي
function [dY, dDef] = sim_policy(dG, dT0, G0, Y0, k_imp, Yb, Defb, H)
    dY = zeros(H, 1); dDef = zeros(H, 1);
    dy_prev = 0;
    for t = 1:H
        dI = 0.1 * dy_prev;
        dY(t) = k_imp * (dG - 0.7 * dT0 + dI);
        Yt = Yb + dY(t);
        Tt = dT0 + 0.2 * Yt;
        dDef(t) = ((G0 + dG) - Tt) - Defb;
        dy_prev = dY(t);
    end
end
