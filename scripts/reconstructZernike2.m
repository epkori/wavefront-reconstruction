function zReconstructed2 = reconstructZernike2(xmesh_norm, ymesh_norm,j_max, coeffs2,i_outpupil)



Z2 =  zernikeBasis2(j_max,xmesh_norm,ymesh_norm);
zReconstructed2_ = Z2 *coeffs2;

% set all locations without displacement values as nan
zReconstructed2_(i_outpupil) = nan;
zReconstructed2 = reshape(zReconstructed2_,size(xmesh_norm));

end
