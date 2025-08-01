function danweiqiu()
% 生成彩色网格椭球（还原目标风格）
% =================================

% 2. 生成球坐标网格
n = 50;  % 网格密度（越大越光滑）
[theta, phi] = meshgrid(linspace(0, 2*pi, n), linspace(0, pi, n));

% 3. 计算椭球直角坐标（参数方程）
x = sin(phi) .* cos(theta);
y = sin(phi) .* sin(theta);
z = cos(phi);

% 4. 绘制彩色网格椭球
mesh(x, y, z, ...
     'EdgeColor', 'interp', ...  % 网格线：彩色渐变（关键！）
     'FaceColor', 'none', ...    % 面：无填充（保留纯网格）
     'CData', z);                % 用 z 坐标控制颜色（可换成 x/y 或自定义）

% 5. 颜色与美化设置
colormap(jet);   % 经典蓝→绿→黄→红渐变（与目标图风格一致）
colorbar('Location', 'southoutside');  % 颜色条放底部

axis equal tight;  % 等比例 + 紧凑显示（避免拉伸变形）
xlabel('X', 'FontSize', 12);
ylabel('Y', 'FontSize', 12);
zlabel('Z', 'FontSize', 12);
title('彩色网格椭球（还原目标风格）', 'FontSize', 14);
end