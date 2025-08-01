function [pf,V]=minV_Envelope2(X,allX,t)
global k
[Gm1,Um1] = MinVolEllipse(X', 1e-4);
pf=plot2D_envelop22(k,X,Gm1,Um1,allX,t);
k=k+1;
[~,b]=eigs(Gm1);
b=(1./diag(b)).^0.5;
V=pi*b(1)*b(2);
end