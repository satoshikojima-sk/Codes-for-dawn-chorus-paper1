function [divprobmat, conprobmat, idmat] = sl_transmat(sylcls,gapdur,gapmax)
% Usage: [divprobmat, conprobmat, idmat] = sl_transmat(sylcls,gapdur,gapmax)
% row = current syllable, column = next syllable
% last row indicates "start" state
% last column indicates "end" state
% output
%   divprobmat ... divergence probability
%   conprobmat ... convergence probability
%   idmat ... corresponding indices

nlabel = max(sylcls);
cntmat = zeros(nlabel+1,nlabel+1);
idmat = cell(nlabel+1,nlabel+1);
for n=1:nlabel
    id = find(sylcls(1:end-1)==n & gapdur(1:end-1)<gapmax);
    cntmat(n,1:nlabel) = histcounts(sylcls(id+1),1:nlabel+1);
    for m=1:nlabel
        idmat(n,m) = {id(sylcls(id+1)==m)};
    end
    idT = find(sylcls==n & (gapmax<gapdur | gapdur==0));
    cntmat(n,nlabel+1) = length(idT);
    idmat(n,nlabel+1) = {idT};
    idS = find(sylcls(2:end)==n & gapmax<gapdur(1:end-1))+1;
    cntmat(nlabel+1,n) = length(idS);
    idmat(nlabel+1,n) = {idS};    
end
divprobmat = cntmat./repmat(sum(cntmat,2),1,nlabel+1);
divprobmat(isnan(divprobmat)) = 0;
conprobmat = cntmat./repmat(sum(cntmat,1),nlabel+1,1);
conprobmat(isnan(conprobmat)) = 0;
