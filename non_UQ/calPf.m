function pf=calPf(X,G,Um,Xall,sigma0,sig,sigplot,ii,mmm,mu0)
global kk
if size(Um,1)~=1
    Um=Um';
end

if size(mu0,1)~=1
    mu0=mu0';
end
% figure(i)
% M=100;
% hold on
% scatter(Xall(:,1),Xall(:,2),'.','g')
% scatter(X(:,1),X(:,2))

% tq=linspace(-pi,pi,M); % for display purposes, M is the number of points on the ellipse
% [Ve0,De0]=eigs(G,4,'smallestabs');    
% De0=1./sqrt(diag(De0));
% [l10,Ie0] = max(De0);
% l11=De0(setdiff([1,2],Ie0));
% veig0=Ve0(:,Ie0);
% veig1=Ve0(:,setdiff([1,2],Ie0));
% thu0=atan2(veig0(2),veig0(1));
% l20=De0(setdiff([1 2],Ie0));
% U0=[cos(thu0) -sin(thu0);sin(thu0) cos(thu0)]*[l10*cos(tq);l20*sin(tq)];
% plot(U0(1,:)+Um(1),U0(2,:)+Um(2),'lineWidth',1.5,'Color','b')
% quiver(Um(1), Um(2), veig0(1)*sqrt(l10), veig0(2)*sqrt(l10), '-m', 'LineWidth',2);
% quiver(Um(1), Um(2), veig1(1)*sqrt(l11), veig1(2)*sqrt(l11), '-k', 'LineWidth',2);

%计算真实失效概率
qq0=(Xall-mu0)*G.*(Xall-mu0);
qq0=sum(qq0');
pf=length(find(qq0-1>0))/length(Xall);
% 
% sigma0=[sigma0(1,1),sigma0(2,2),sigma0(3,3),sigma0(4,4)];
X_UD=2*(rand(1e6,size(X,2))-0.5).*sigma0*6+mu0;
qq1=(X_UD-mu0)*G.*(X_UD-mu0);
qq1=sum(qq1');
ind1=find(qq1-1<0);

if sigplot==1
    figure(kk)
    for i=1:size(X,2)-1

        mm=[i+1:size(X,2)]  ;
        for j=1:length(mm)

            subplot(size(X,2)-1,size(X,2)-1,(i-1)*(size(X,2)-1)+i-1+j)
    %         figure((i-1)*size(X,2)+j)
            hold on
    %         scatter(Xall(1:1e4,i),Xall(1:1e4,mm(j)),'.','k')
            if sig==6|sig==7
                plot(X_UD(ind1,i),X_UD(ind1,mm(j)),'r.','MarkerSize',2);            
                plot(Xall(1:1e3,i),Xall(1:1e3,mm(j)),'k.','MarkerSize',2);
            else
                plot(Xall(1:1e2,i),Xall(1:1e2,mm(j)),'k.','MarkerSize',2);
                plot(X_UD(ind1,i),X_UD(ind1,mm(j)),'r.','MarkerSize',2);
            end
            scatter(X(:,i),X(:,mm(j)),80,'.','g')
            xlabel(['\itx','\rm_',num2str(i)],'FontSize',10,'Fontname', 'Times New Roman');
            ylabel(['\itx','\rm_',num2str(mm(j))],'FontSize',10,'Fontname', 'Times New Roman');
            box on
            grid on
    %         axis equal

            hold off
            set(gca,'fontsize',10 ,'Fontname', 'Times New Roman');%,'FontWeight','bold'
    %         set(gcf,'Units','centimeters','Position',[6 6 8 8]);
        end
    end
    set(gcf,'Units','centimeters','Position',[6 6 20 20]);
    filename=['体积包络-',num2str(ii),'-',num2str(mmm),'-',num2str(sig)];
    %savefigure(filename)
    kk=kk+1;
end
end

