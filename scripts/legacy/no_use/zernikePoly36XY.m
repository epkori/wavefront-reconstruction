function z = zernikePoly36XY(x,y)

z = nan(1,36);
z(1) = 1;
z(2) = 2*y;
z(3) = 2*x;
z(4) = sqrt(6)*2*x*y;
z(5) = sqrt(3)*(2*x^2+2*y^2-1);

