function value = myScore(target,output)
assert(iscolumn(target) && isequal(size(target),size(output)))
value = 20*log10(norm(target)/max(eps,norm(output-target)));
end
