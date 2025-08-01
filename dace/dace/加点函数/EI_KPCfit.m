function ei=EI_KPCfit(x,dmodel,Ymin)
%对任意点x进行计算，求其EI值
%Ymin为当前所有样本中最小值
[n m]=size(x);
if n==1
[y,~,s]=predictor(x,dmodel);
else
    [y,s]=predictor(x,dmodel);
end
s=sqrt(s);
if isempty(Ymin)
    ei=ones(n,1);
else
    y1=repmat(Ymin,n,1)-y;%Ymin-y(x)
    ei=zeros(n,1);
    id=find(s>0);
    if isempty(id)==0
        u=y1(id)./s(id);
        PHI=normcdf(u,0,1) ;%累积正太积分，以u左侧的正太函数积分，均值为0，方差为1
        phi=normpdf(u,0,1);%正太函数在x=u处的概率密度
        ei(id)=y1.*PHI+s.*phi;%论文公式（11）算得EI
    end
    id=find(s==0); 
    if isempty(id)==0
        e=y1(id);
        e(e<0)=0;
        ei(id)=e;
    end
end
ei=-ei;
end