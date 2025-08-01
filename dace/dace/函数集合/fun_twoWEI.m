function y=fun_twoWEI(x)
   %Á½Î¬º¯Êý
   [N dim]=size(x);
   x(1)=x(:,1);x(2)=x(:,2);
   for i=1:dim
       a(i)=3.5/(1+(x(i)-5)^2)+2.2/(1+((x(i)-15)^2)/10)+1.2/(1+(((x(i)-25)^2)/30));
   end
   y=10-sum(a);
end