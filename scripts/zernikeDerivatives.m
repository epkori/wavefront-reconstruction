function [dzdxy_eq,dzdxy] = zernikeDerivatives(xx,yy,j_max, USE_ONLY_SPHERICAL)
arguments
    xx
    yy
    j_max
    USE_ONLY_SPHERICAL = 0
end

dzdx = nan(length(xx(:)),j_max+1);
dzdy = nan(length(xx(:)),j_max+1);
dzdxy = nan(2*length(xx(:)),j_max+1);

%%
%
dzdx(:,1) = 0;
dzdx(:,2) = 0;
dzdx(:,3) = 2;
dzdx(:,4) = sqrt(6)*2 * yy(:);
dzdx(:,5) = sqrt(3)*4 * xx(:);
dzdx(:,6) = sqrt(6)*2 * xx(:);
dzdx(:,7) = sqrt(8)*6 * xx(:).*yy(:);
dzdx(:,8) = sqrt(8)*6 * xx(:).*yy(:);
dzdx(:,9) = sqrt(8)*(9*xx(:).^2+3*yy(:).^2-2);
dzdx(:,10)= sqrt(8)*(3*xx(:).^2-3*yy(:).^2);
dzdx(:,11)= sqrt(10)*(12*xx(:).^2.*yy(:) - 4*yy(:).^3);
dzdx(:,12)= sqrt(10)*(24*xx(:).^2.*yy(:) + 8*yy(:).^3 - 6*yy(:));
dzdx(:,13)= sqrt(5) *(24*xx(:).^3 + 24*xx(:).*yy(:).^2 -12*xx(:));
dzdx(:,14)= sqrt(10)*(16*xx(:).^3 - 6*xx(:));
dzdx(:,15)= sqrt(10)*(4*xx(:).^3 - 12*xx(:).*yy(:).^2);
dzdx(:,16)= sqrt(12)*(20*xx(:).^3.*yy(:) - 20*xx(:).*yy(:).^3 );
dzdx(:,17)= sqrt(12)*(60*xx(:).^3.*yy(:) + 20*xx(:).*yy(:).^3 -24*xx(:).*yy(:));
dzdx(:,18)= sqrt(12)*(40*xx(:).^3.*yy(:) + 40*xx(:).*yy(:).^3 -24*xx(:).*yy(:));
dzdx(:,19)= sqrt(12)*(50*xx(:).^4 + 60*xx(:).^2.*yy(:).^2 + 10*yy(:).^4 - 36* xx(:).^2 - 12*yy(:).^2 +3);
dzdx(:,20)= sqrt(12)*(25*xx(:).^4 - 30*xx(:).^2.*yy(:).^2 - 15*yy(:).^4 - 12* xx(:).^2 + 12*yy(:).^2);
dzdx(:,21)= sqrt(12)*(25*xx(:).^4 - 30*xx(:).^2.*yy(:).^2 + 5*yy(:).^4);

%
dzdy(:,1) = 0;
dzdy(:,2) = 2;
dzdy(:,3) = 0;
dzdy(:,4) = sqrt(6)*2 * xx(:);
dzdy(:,5) = sqrt(3)*4 * yy(:); % defocus
dzdy(:,6) = sqrt(6)*-2 * yy(:);
dzdy(:,7) = sqrt(8)*(3*xx(:).^2-3*yy(:).^2);   
dzdy(:,8) = sqrt(8)*(3*xx(:).^2+9*yy(:).^2-2);  
dzdy(:,9) = sqrt(8)* 6 * xx(:).*yy(:);
dzdy(:,10)= sqrt(8)*-6 * xx(:).*yy(:);
dzdy(:,11)= sqrt(10)*(4*xx(:).^3 - 12*xx(:).*yy(:).^2);
dzdy(:,12)= sqrt(10)*(8*xx(:).^3 + 24*xx(:).*yy(:).^2 - 6*xx(:));
dzdy(:,13)= sqrt(5)*(24*xx(:).^2 .*yy(:) + 24*yy(:).^3 - 12*yy(:));
dzdy(:,14)= sqrt(10)*(-16*yy(:).^3 + 6*yy(:));
dzdy(:,15)= sqrt(10)*(-12*xx(:).^2.*yy(:) + 4*yy(:).^3);
dzdy(:,16)= sqrt(12)*(5*xx(:).^4 - 30*xx(:).^2.*yy(:).^2 + 5*yy(:).^4);
dzdy(:,17)= sqrt(12)*(15*xx(:).^4 + 30*xx(:).^2.*yy(:).^2 - 25*yy(:).^4 - 12*xx(:).^2 + 12*yy(:).^2);
dzdy(:,18)= sqrt(12)*(10*xx(:).^4 + 60*xx(:).^2.*yy(:).^2 + 50*yy(:).^4 - 12*xx(:).^2 - 36*yy(:).^2 + 3);
dzdy(:,19)= sqrt(12)*(40*xx(:).^3.*yy(:) + 40*xx(:).*yy(:).^3 - 24*xx(:).*yy(:));
dzdy(:,20)= sqrt(12)*(-20*xx(:).^3.*yy(:) - 60*xx(:).*yy(:).^3 + 24*xx(:).*yy(:));
dzdy(:,21)= sqrt(12)*(-20*xx(:).^3.*yy(:) + 20*xx(:).*yy(:).^3);

%% eq. version?
[Zc,unZc]= zernikeBasis2(j_max,xx,yy, false);  % 1:j_max+1 


dzdx_eq = nan(length(xx(:)),j_max+1);
dzdy_eq = nan(length(yy(:)),j_max+1);

for j = 0:j_max
    n = ceil((-3+sqrt(9+8*j))/2);
    m = 2*j-n*(n+2);

    Normfactor_n_m = sqrt(2*(n+1)/(1+deltafunc(m,0)));

    % disp([j,n,m]);

    if m>=0
        mnew_tm1x = abs(m)+1;
        mnew_tm2x = abs(m)-1;
        mnew_tm1y = -(abs(m)+1);
        mnew_tm2y = -(abs(m)-1);
    elseif m <0
        mnew_tm1x = -(abs(m)+1);
        mnew_tm2x = -(abs(m)-1);
        mnew_tm1y = (abs(m)+1);
        mnew_tm2y = (abs(m)-1);
    % else 
    %     mnew_tm1x =0;
    %     mnew_tm2x = 0;
    %     mnew_tm1y =0;
    %     mnew_tm2y = 0;
    end

    % term1
    tm1x = 0;
    tm1y = 0;
    for nnew = abs(m)+1 : 2 : n-1
        if ~isempty(nnew)
            j_tm1x = (nnew*(nnew+2)+mnew_tm1x)/2;
            j_tm1y = (nnew*(nnew+2)+mnew_tm1y)/2;
            % disp('nnew,mnew_tm1x,j_tm1x,j_tm1y');
            % [nnew,mnew_tm1x,j_tm1x,j_tm1y]
            tm1x = tm1x + (nnew+1).* unZc(:,j_tm1x+1);
            tm1y = tm1y + (nnew+1).* unZc(:,j_tm1y+1);
        end
    end
    
    % term2
    tm2x = 0;
    tm2y = 0;
    if m~=0
        for nnew = abs(m)-1 : 2 : n-1
            j_tm2x = (nnew*(nnew+2)+mnew_tm2x)/2;
            j_tm2y = (nnew*(nnew+2)+mnew_tm2y)/2;
            % [j_tm2x,j_tm2y]
    
           % if 1-deltafunc(m,0) ~= 0 && 1-deltafunc(m,-1)~=0
                tm2x = tm2x + (nnew+1).* unZc(:,j_tm2x+1);
            %end
            %if 1-deltafunc(m,0) ~= 0 && 1-deltafunc(m,1)~=0
                tm2y = tm2y + (nnew+1).* unZc(:,j_tm2y+1);
            %end
        end
    end

    % final
    if ((m == 0) || (n <=3)) && USE_ONLY_SPHERICAL

        dzdx_eq(:,j+1) = Normfactor_n_m.*(1+deltafunc(m,0)) .* ...
            (...
                tm1x + ...
                (1-deltafunc(m,0)).*(1-deltafunc(m,-1)).*tm2x...
             );
        if m>=0
            dzdy_eq(:,j+1) =  Normfactor_n_m.*(1+deltafunc(m,0))*1 .* ...
                (...
                tm1y - ...
                (1-deltafunc(m,0)).*(1-deltafunc(m,1)).*tm2y...
                );
        elseif m<0
            dzdy_eq(:,j+1) =  Normfactor_n_m.*(1+deltafunc(m,0))*-1 .* ...
                (...
                tm1y - ...
                (1-deltafunc(m,0)).*(1-deltafunc(m,1)).*tm2y...
                );
        end
    elseif ~USE_ONLY_SPHERICAL
        dzdx_eq(:,j+1) = Normfactor_n_m.*(1+deltafunc(m,0)) .* ...
            (...
                tm1x + ...
                (1-deltafunc(m,0)).*(1-deltafunc(m,-1)).*tm2x...
             );
        if m>=0
            dzdy_eq(:,j+1) =  Normfactor_n_m.*(1+deltafunc(m,0))*1 .* ...
                (...
                tm1y - ...
                (1-deltafunc(m,0)).*(1-deltafunc(m,1)).*tm2y...
                );
        elseif m<0
            dzdy_eq(:,j+1) =  Normfactor_n_m.*(1+deltafunc(m,0))*-1 .* ...
                (...
                tm1y - ...
                (1-deltafunc(m,0)).*(1-deltafunc(m,1)).*tm2y...
                );
        end

    else
        dzdy_eq(:,j+1) = 0;
        dzdx_eq(:,j+1) = 0;

    end
end

%%
dzdxy_eq = dzdxy;
for j = 0:j_max
    dzdxy(:,j+1) = [dzdx(:,j+1);dzdy(:,j+1)];

    dzdxy_eq(:,j+1) = [dzdx_eq(:,j+1);dzdy_eq(:,j+1)];
end

err = dzdxy-dzdxy_eq;

end




function d = deltafunc(a,b)

if a == b
    d = 1;
else
    d = 0;
end

end