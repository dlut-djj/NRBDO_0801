function [M,LE,Pcr] = simulator(X_trans)
%input
i = 1; j = 1;
fileID = fopen("simulator//input.txt","a");
while 1
    [line,row] = size(X_trans);
    if j == line
        break
    else
        j = j+1;
    while 1
        fprintf(fileID,"%d/t",i)
        fprintf(fileID,"%d/t",X_trans(j,i));
        i = i+1;
        if i == row+2
            fprintf(fileID,"/n");
            i = 1;
            break
        end
    end
    
end
%simulator
system('call C:\SIMULIA\Commands\abq2020 cae noGUI=zhijin\jin_bao.py');%[M,LE,Pcr]修改
delete *.rpy
delete *.abq
delete *.msg
delete *.sel
delete *.sta
delete *.mdl
delete *.pac
delete *.prt
delete *.stt
delete *.dat
delete *.res
delete *.com
delete *.inp
delete *.jnl
delete *.log
delete *.sim
%output
output = importdata("simulator//output.txt");
M=output(:,1);LE = output(:,2);Pcr = output(:,3);
end
