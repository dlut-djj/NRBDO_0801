function [pf,V]=minV_Envelope(X,allX)
global k
[Gm1,Um1] = MinVolEllipse(X', 1e-4);%最小体积椭球计算协方差矩阵（椭球形状和方向）和均值矩阵（椭球中心点）
pf=plot2D_envelop(k,X,Gm1,Um1,allX);%绘制二维椭球，k代表图像编号
k=k+1;
[~,b]=eigs(Gm1);%椭球协方差矩阵分解
b=(1./diag(b)).^0.5;%
V=pi*b(1)*b(2);
end