% plot rough bergomi vs heston vol path

addpath(genpath('..'));
rng(2026);

% params
theta = [0.04, 0.1, 1.9, -0.9];
heston = [2, 0.04, 0.5];
N = 500;
T = 1;
dt = T/N;
t = (0:N)'*dt;

% rough bergomi
X1 = rb_cov(theta(2), N)*randn(2*N, 1);
What = [0; T^theta(2)*X1(1:N)];
Vr = theta(1)*exp(theta(3)*What-0.5*theta(3)^2*t.^(2*theta(2)));

% heston
vh = zeros(N+1, 1);
vh(1) = theta(1);
for i = 1:N
    v = max(vh(i), 0);
    vh(i+1) = vh(i)+heston(1)*(heston(2)-v)*dt+...
        heston(3)*sqrt(v*dt)*randn;
end

% plot
fig = figure;
theme(fig, 'light');
plot(t, 100*sqrt(Vr), t, 100*sqrt(max(vh, 0)), 'linewidth', 1);
xlabel('t (years)');
ylabel('volatility (%)');
legend(sprintf('rough Bergomi (H = %.1f)', theta(2)), 'Heston');
title('Volatility paths');
grid on;
out_file = fullfile('..', 'results', 'figures', 'vol_paths.png');
print('-dpng', '-r300', out_file);
