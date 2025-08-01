function y=fun_cosine(x)
   [N dim]=size(x);
   for ii=1:dim
       y11(:,ii)=cos(5*pi.*x(:,ii));
       y22(:,ii)=x(:,ii).^2;
   end
   y=-(-0.1.*sum(y11,2)-sum(y22,2));
end