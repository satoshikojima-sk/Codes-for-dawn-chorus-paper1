% sl4_dev batch proces
clear

% function handle
iniproc = sl4_dev('initialprocess');
defparam = sl4_dev('defaultparameters');
% get default parameters
gh = feval(defparam);
% initial process option
readtype = 2; % 'all'(1), 'song'(2)
timetype = 2; % 'SAP'(1), 'tRec'(2)
% target
trgpath = {
% 'C:\Projects\SensPeriodAnalysis\002_Rd002-Bk'
% 'C:\Projects\SensPeriodAnalysis\003_Bl015-Or'
% 'C:\Projects\SensPeriodAnalysis\004_Wh41-Or'
% 'C:\Projects\SensPeriodAnalysis\005_Pr-Yl94'
% 'C:\Projects\SensPeriodAnalysis\006_Pk-Yl93'
% 'C:\Projects\SensPeriodAnalysis\007_Gr-Gr81'
% 'C:\Projects\SensPeriodAnalysis\008_Pr-Or'
% 'C:\Projects\SensPeriodAnalysis\009_Wh44-Pr'  
% 'C:\Projects\SensPeriodAnalysis\010_Yl100-Br' 
%  'C:\Projects\SensPeriodAnalysis\011_Yl2-Rd'
 'C:\Projects\SensPeriodAnalysis\f03_Gr-Pr'
 'C:\Projects\SensPeriodAnalysis\f06_Bl017-Rd'

%'D:\data\genepro\a01_LBl5-Gr'
%'D:\data\genepro\a02_Or-Rd'
%'D:\data\genepro\a03_Yl-Rd'
%'D:\data\genepro\a04_Rd-Gr'
%'D:\data\genepro\a05_n-Or'
%'D:\data\genepro\a06_Rd-Rd'
%'D:\data\genepro\a07_Bl-n'
%'D:\data\genepro\a08_Bl-Bk'
};

dailyflg = 0;
if dailyflg==1
    for t=1:length(trgpath)
        d = dir(trgpath{t});
        isdir = [d.isdir];
        dn = {d.name};
        dirname = {d(isdir==1&cellfun(@length,dn)>2).name};
        cdn  = char(dirname);
        dirname = cellstr([repmat([trgpath{t} filesep],length(dirname),1) cdn]);
        %%
        for n=1:length(dirname)
            fprintf('%s',dirname{n});
            gh.rp = dirname{n};
            tic;
            iniproc(gh,readtype,timetype);
            et = toc;
            fprintf('\t%0.2f\n',et);
        end
    end
else
    for t=1:length(trgpath)
        fprintf('%s',trgpath{t});
        gh.rp = trgpath{t};
        tic;
        iniproc(gh,readtype,timetype);
        et = toc;
        fprintf('\t%0.2f\n',et);
    end
end
