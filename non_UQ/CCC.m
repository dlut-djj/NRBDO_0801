function CCC(X)
% midX=(max(X)+min(X))/2;
% RX=(max(X)-min(X))/2;
% XX=(X-midX)./RX;
% XM=mean(X);
% XR=max(X)-XM;
% DX=diag(XR);
% U=(DX^-1*(X-XM)')';
% R=eye(3);
% [Gm,Um] = MinVolEllipse(U', 1e-4);
% Rm=(Gm^-1);
% % R(1,2)=(Gm(1,1)-Gm(2,2))/(Gm(1,1)+Gm(2,2));
% [DD]=eigs(Rm);
cx=corrcoef(X)
R=eye(3);
[Gm,Um] = MinVolEllipse(X', 1e-4);
Rm=(Gm^-1);
% R(1,2)=(Gm(1,1)-Gm(2,2))/(Gm(1,1)+Gm(2,2));
[DD]=eigs(Rm);
% R(1,2)=(DD(2)-DD(1))/(DD(1)+DD(2));
R(1,2)=(DD(1)-DD(2))/(DD(1)+DD(2));
R(1,3)=(DD(3)-DD(1))/(DD(3)+DD(1));
R(2,3)=(DD(3)-DD(2))/(DD(3)+DD(2));

R=corrcoef(X);

% R(2,1)=R(1,2);
% C=DX*R*DX;
% G=C^-1;

% figure(1)
% hold on
% scatter(X(:,1),X(:,2))
% Xd=DX^-1*Um;
% M=100;
% tq=linspace(-pi,pi,M); % for display purposes, M is the number of points on the ellipse
% [Ve0,De0]=eig(C);    
% De0=sqrt(diag(De0));
% [l10,Ie0] = max(De0);
% veig0=Ve0(:,Ie0);
% thu0=atan2(veig0(2),veig0(1));
% l20=De0(setdiff([1 2],Ie0));
% U0=[cos(thu0) -sin(thu0);sin(thu0) cos(thu0)]*[l10*cos(tq);l20*sin(tq)];
% plot(U0(1,:)+XM(1)+Xd(1),U0(2,:)+XM(2)+Xd(2),'lineWidth',1.5,'Color','b')
% 
% figure(2)
% hold on
% scatter(U(:,1),U(:,2))
% D0=inv(Gm);
% tq=linspace(-pi,pi,M); % for display purposes, M is the number of points on the ellipse
% [Ve0,De0]=eig(D0);    
% De0=sqrt(diag(De0));
% [l10,Ie0] = max(De0);
% veig0=Ve0(:,Ie0);
% thu0=atan2(veig0(2),veig0(1));
% l20=De0(setdiff([1 2],Ie0));
% U0=[cos(thu0) -sin(thu0);sin(thu0) cos(thu0)]*[l10*cos(tq);l20*sin(tq)];
% plot(U0(1,:)+Um(1),U0(2,:)+Um(2),'lineWidth',1.5,'Color','b')


% figure(3)
% hold on
% scatter(X(:,1),X(:,2))
% D0=R;
% tq=linspace(-pi,pi,M); % for display purposes, M is the number of points on the ellipse
% [Ve0,De0]=eig(D0);    
% De0=sqrt(diag(De0));
% [l10,Ie0] = max(De0);
% veig0=Ve0(:,Ie0);
% thu0=atan2(veig0(2),veig0(1));
% l20=De0(setdiff([1 2],Ie0));
% U0=[cos(thu0) -sin(thu0);sin(thu0) cos(thu0)]*[l10*cos(tq);l20*sin(tq)];
% plot(U0(1,:),U0(2,:),'lineWidth',1.5,'Color','b')

figure(2)
hold on
M=100;
scatter(X(:,1),X(:,2))
D0=R(1:2,1:2);
tq=linspace(-pi,pi,M); % for display purposes, M is the number of points on the ellipse
[Ve0,De0]=eig(D0);    
De0=sqrt(diag(De0));
[l10,Ie0] = max(De0);
veig0=Ve0(:,Ie0);
thu0=atan2(veig0(2),veig0(1));
l20=De0(setdiff([1 2],Ie0));
U0=[cos(thu0) -sin(thu0);sin(thu0) cos(thu0)]*[l10*cos(tq);l20*sin(tq)];
plot(U0(1,:),U0(2,:),'lineWidth',1.5,'Color','b')


qq0=(kF-m0')*C_eps.*(kF-m0');
qq0=sum(qq0');
pf_eps=length(find(qq0-1>0))/length(F);
a_eps=pi*l10*l20;

end