function [pf,veig0]=plot2D_envelop1(i,X,G,Um,Xall)
%%%
%input_var:图形窗口编号,当前分析的数据点集（二维矩阵）,G椭球协方差矩阵，Um椭圆中心点，Xall全部数据集
%%%
if size(Um,1)~=1
    Um=Um';%保证是行向量
end

figure(i)
M=100;
hold on
scatter(Xall(:,1),Xall(:,2),'.','g')%绘制所有数据
scatter(X(:,1),X(:,2))

tq=linspace(-pi,pi,M); %生成一系列横坐标
[Ve0,De0]=eigs(G,2,'smallestabs');%计算G的两个最小特征值和特征向量    
De0=1./sqrt(diag(De0));%计算特征值倒数的平方根
[l10,Ie0] = max(De0);%找到最大的半轴长度及索引
l11=De0(setdiff([1,2],Ie0));%确定另一半轴长度
veig0=Ve0(:,Ie0);%长轴方向特征向量
veig1=Ve0(:,setdiff([1,2],Ie0));%短轴特征向量
thu0=atan2(veig0(2),veig0(1));%计算长轴与X轴夹角
l20=De0(setdiff([1 2],Ie0));%短轴长度
U0=[cos(thu0) -sin(thu0);sin(thu0) cos(thu0)]*[l10*cos(tq);l20*sin(tq)];%旋转后椭圆点上的坐标
plot(U0(1,:)+Um(1),U0(2,:)+Um(2),'lineWidth',1.5,'Color','b')%将旋转后的椭圆平移到中心点Um绘图
quiver(Um(1), Um(2), veig0(1)*sqrt(l10), veig0(2)*sqrt(l10), '-m', 'LineWidth',2);%绘制长轴箭头
quiver(Um(1), Um(2), veig1(1)*sqrt(l11), veig1(2)*sqrt(l11), '-k', 'LineWidth',2);%绘制短轴箭头

%计算真实失效概率
qq0=(Xall-Um)*G.*(Xall-Um);%计算每个数据点到椭圆中心的距离平方分量
qq0=sum(qq0');%求和得到距离平方量
pf=length(find(qq0-1>0))/length(Xall);%计算在椭圆外侧的点即为失效概率

m95=[mean(Xall(:,1));mean(Xall(:,2))];%计算95%置信椭圆的中心（数据均值）
D=cov(Xall(:,1),Xall(:,2));%计算数据协方差矩阵
[Ve,De]=eig(D);%计算特征值，特征向量
De=sqrt(diag(De));%标准差在特征方向的分量
[l1,Ie] = max(De);%找到最大的标准差分量（对应长轴方向）
l10=l1*9.21^0.5;%长轴长度
l20=De(setdiff([1 2],Ie))*9.21^0.5;%短轴长度

veig0=Ve(:,Ie);
thu0=atan2(veig0(2),veig0(1));%计算倾角

U0=[cos(thu0) -sin(thu0);sin(thu0) cos(thu0)]*[l10*cos(tq);l20*sin(tq)];%生成椭圆并绘制
plot(U0(1,:)+m95(1),U0(2,:)+m95(2),'lineWidth',1.5,'Color','r')

axis equal% 保证x、y轴单位长度一致（避免椭圆因比例问题变形）
grid on%显示网格线
box on%显示图形边框
% D1=Ve'*diag([l20,l10])*Ve;
% qq0=(Xall-m95')*inv(D1).*(Xall-m95');
% qq0=sum(qq0');
% pf=length(find(qq0-1>0))/length(Xall);


end

