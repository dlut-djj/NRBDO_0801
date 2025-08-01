function [pf1,Volum]=BS_CCC(X,allX)
global k
[pf_minv,V_minv]=minV_Envelope(X,allX);

miux=mean(X);
Radisx=(max(X)-min(X))/2;
Rx=corrcoef(X);
[Er,Ev]=eigs(Rx,2,'smallestabs');%获取最小的两个特征值及特征向量
Semi_cc=erfen(X,miux,Radisx,Er,allX);
Gcc=Er'*diag(1./[Semi_cc(1),Semi_cc(2)].^2)*Er;
% pf1=plot2D_envelop1(2,X,G1,miux,allX);
pf_cc=plot2D_envelop(k,X,Gcc,miux,allX);
k=k+1;
V_cc=Semi_cc(1)*Semi_cc(2)*pi;


Cx=cov(X);
[Er1,Ev1]=eigs(Cx,2,'smallestabs');
Nsim=50;
aL=0;aU=1;
aSemiaxis=[];aErs=[];
for i=1:Nsim

    ind=randi([1,length(X)],ceil(length(X)*0.95),1);
    Xs=X(ind,:);
    miuxs=mean(Xs);
%     Cxs=corrcoef(Xs);
    Cxs=cov(Xs);
    [Ers,~]=eigs(Cxs);
%     Semiaxis=erfen(X,miuxs,Radisx,Ers,aL,aU,allX,i);
    Semiaxis=Opt_ga(X,miuxs,Radisx,Ers,aL,aU,allX,i);
    aErs=[aErs;Ers];
    aSemiaxis=[aSemiaxis,Semiaxis];
end

%计算扩张后的椭圆半长轴
Cz_down=sort(aSemiaxis(1,:));
Dz_down=sort(aSemiaxis(2,:));
Cz_New=Cz_down(ceil(Nsim*0.95));
Dz_New=Dz_down(ceil(Nsim*0.95));
%计算扩张后特征矩阵
Gnew=Er1'*diag(1./[Cz_New,Dz_New].^2)*Er1;

pf=plot2D_envelop(k,X,Gnew,miux,allX);
k=k+1;
V=pi*Cz_New*Dz_New;
pf1=[pf_minv,pf_cc,pf];
Volum=[V_minv,V_cc,V];
end
