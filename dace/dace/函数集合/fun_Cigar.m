function y=fun_Cigar(x)
   [N dim]=size(x);
   for ii=2:dim
       y11(:,ii)=x(:,ii).^6;
   end
   y=x(:,1).^2+10^6.*sum(y11,2);
end