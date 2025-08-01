function xnew = U_Addpoint(Kriging_LE,Kriging_Pcr)
fun1 = @(x)fun_LE(x,Kriging_LE);
%计算U_LE;U_Pcr;U_M指标
fun2 = @(x)fun_Pcr(x,Kriging_Pcr);
lb1 = ones(1,5)*-1;lb2 = ones(1,5)*-1;
ub1 = ones(1,5);ub2 = ones(1,5);
options = optimoptions('ga', 'PlotFcn', @gaplotbestf,'MaxGenerations',100,'PopulationSize',500);
[xmma1,f0val1] = ga(fun1,5,[],[],[],[],lb1,ub1,[],options);
[xmma2,f0val2] = ga(fun2,5,[],[],[],[],lb2,ub2,[],options);
xnew = [xmma1;xmma2];
end

function U_LE = fun_LE(x,Kriging_LE)
[LE,~,LE_sigma,~] = predictor(x,Kriging_LE);
U_LE = abs(0.4-LE)./LE_sigma;
end

function U_Pcr = fun_Pcr(x,Kriging_Pcr)
[Pcr,~,Pcr_sigma,~] = predictor(x,Kriging_Pcr);
U_Pcr = abs(Pcr-1.1)./Pcr_sigma;
end