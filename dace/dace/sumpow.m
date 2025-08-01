function [y] = sumpow(index,A)
%function [y] = sumpow(xx)
%http://www.sfu.ca/~ssurjano/sumpow.htmls

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% SUM OF DIFFERENT POWERS FUNCTION
%
% Authors: Sonja Surjanovic, Simon Fraser University
%          Derek Bingham, Simon Fraser University
% Questions/Comments: Please email Derek Bingham at dbingham@stat.sfu.ca.
%
% Copyright 2013. Derek Bingham, Simon Fraser University.
%
% THERE IS NO WARRANTY, EXPRESS OR IMPLIED. WE DO NOT ASSUME ANY LIABILITY
% FOR THE USE OF THIS SOFTWARE.  If software is modified to produce
% derivative works, such modified software should be clearly marked.
% Additionally, this program is free software; you can redistribute it 
% and/or modify it under the terms of the GNU General Public License as 
% published by the Free Software Foundation; version 2.0 of the License. 
% Accordingly, this program is distributed in the hope that it will be 
% useful, but WITHOUT ANY WARRANTY; without even the implied warranty 
% of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU 
% General Public License for more details.
%
% For function details and reference information, see:
% http://www.sfu.ca/~ssurjano/
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% INPUT:
%
% xx = [x1, x2, ..., xd]
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% xx = A(index,:);
% 
% d = length(xx);
% sum = 0;
% 
% for ii = 1:d
%     xi = xx(ii);
%     new = (abs(xi-0.5))^(ii+1);
%         %new = (abs(xi))^(ii+1);
%     sum = sum + new;
% end
% 
% y = sum;

old = 'E:\InHand\paperf\txt\';
old = [old num2str(index) '.txt'];

new = 'E:\InHand\paperf\Case_1\ISIGHT\';
new = [new 'new.txt'];
copyfile(old, new);

% system('call E:\SIMULIA\Commands\abq2018.bat cae noGUI=E:\LDC\InHand\paperf\Case_2\ISIGHT\case2_01-10.py');

system('call D:\SIMULIA\Commands\abq2022.bat cae noGUI=E:\InHand\paperf\Case_1\ISIGHT\abaqus.py');

y=importdata('E:\InHand\paperf\Case_1\ISIGHT\BucklingLoad.txt');
y=-y;

end
