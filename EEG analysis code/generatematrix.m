tic
%first output matrix A or B from brainstorm

conn_matrix=furuihan_s1_startdrink_granger; % change name according to group

A_delta=conn_matrix.TF(:,1,1);  
A_theta=conn_matrix.TF(:,1,2);  
A_alpha=conn_matrix.TF(:,1,3);  
A_beta=conn_matrix.TF(:,1,4);  
A_gamma1=conn_matrix.TF(:,1,5);  
A_gamma2=conn_matrix.TF(:,1,6); 

A_delta_matrix = zeros(64);
A_theta_matrix = zeros(64);
A_alpha_matrix = zeros(64);
A_beta_matrix = zeros(64);
A_gamma1_matrix = zeros(64);
A_gamma2_matrix = zeros(64);

% 计算左下三角部分的索引
idx = 1;
for i = 1:64
    for j = 1:i
        A_delta_matrix(i,j) = A_delta(idx);
        A_theta_matrix(i,j) = A_theta(idx);
        A_alpha_matrix(i,j) = A_alpha(idx);
        A_beta_matrix(i,j) = A_beta(idx);
        A_gamma1_matrix(i,j) = A_gamma1(idx);
        A_gamma2_matrix(i,j) = A_gamma2(idx);
        idx = idx + 1;
    end
end

% 补全右上三角部分(对称矩阵情况)
A_delta_matrix = A_delta_matrix + triu(A_delta_matrix',1);
A_theta_matrix = A_theta_matrix + triu(A_theta_matrix',1);
A_alpha_matrix = A_alpha_matrix + triu(A_alpha_matrix',1);
A_beta_matrix = A_beta_matrix + triu(A_beta_matrix',1);
A_gamma1_matrix = A_gamma1_matrix + triu(A_gamma1_matrix',1);
A_gamma2_matrix = A_gamma2_matrix + triu(A_gamma2_matrix',1);

A_delta_matrix(isnan(A_delta_matrix))=0;
A_theta_matrix(isnan(A_theta_matrix))=0;
A_alpha_matrix(isnan(A_alpha_matrix))=0;
A_beta_matrix(isnan(A_beta_matrix))=0;
A_gamma1_matrix(isnan(A_gamma1_matrix))=0;
A_gamma2_matrix(isnan(A_gamma2_matrix))=0;

save('B_delta_matrix.txt', 'A_delta_matrix', '-ascii');  % 保存为ASCII文本格式，注意更换名称
save('B_theta_matrix.txt', 'A_theta_matrix', '-ascii');
save('B_alpha_matrix.txt', 'A_alpha_matrix', '-ascii');
save('B_beta_matrix.txt', 'A_beta_matrix', '-ascii');
save('B_gamma1_matrix.txt', 'A_gamma1_matrix', '-ascii');
save('B_gamma2_matrix.txt', 'A_gamma2_matrix', '-ascii');


toc