function coeffs = fitZernike_v2(x, y, z, j_max)

ii_isnan = isnan(z);
ii_outpupil = x.^2+y.^2 >= 1;

Z = zernikeBasis2(j_max,x(~ii_isnan&~ii_outpupil),y(~ii_isnan&~ii_outpupil));

% kick out nan values and locations
z_eff = z(~ii_isnan&~ii_outpupil);

% coeffs = Z\z(:);
coeffs = Z\z_eff(:);

end
