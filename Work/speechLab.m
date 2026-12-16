function fig = speechLab(source,visible)
% Run speechLab from Work. Optional arguments: input WAV path and visibility.
homeDir = fileparts(mfilename('fullpath'));
demo = fullfile(homeDir,'..','Resources','evaluation.wav');
if nargin<1, source=demo; end
if nargin<2, visible='on'; end
x=[]; y=[]; fs=[]; player=[]; current='';
ink=[0.06 0.15 0.22]; teal=[0.02 0.42 0.39]; paper=[0.95 0.97 0.98];
fig=uifigure('Name','Speech Lab','Position',[80 80 1080 720], ...
    'Color',paper,'Visible',visible,'CloseRequestFcn',@closeLab);
movegui(fig,'center')
root=uigridlayout(fig,[3 1],'RowHeight',{62,'1x',38},'Padding',[14 12 14 12]);
root.BackgroundColor=paper;
top=uigridlayout(root,[1 4],'ColumnWidth',{180,'1x',110,110});
top.BackgroundColor=ink;
uilabel(top,'Text','  Speech Lab','FontSize',23,'FontWeight','bold','FontColor','white');
fileLabel=uilabel(top,'Text','Open a recording','FontColor','white','FontSize',13);
uibutton(top,'Text','Load demo','ButtonPushedFcn',@(~,~) loadFile(demo));
uibutton(top,'Text','Open WAV...','ButtonPushedFcn',@browse);
body=uigridlayout(root,[1 2],'ColumnWidth',{268,'1x'},'Padding',[0 0 0 0]);
body.BackgroundColor=paper;
side=uigridlayout(body,[13 2],'ColumnWidth',{'1x',90},...
    'RowHeight',{32,34,34,34,32,34,34,48,42,30,40,36,'1x'},...
    'Padding',[16 10 16 8],'RowSpacing',6);
side.BackgroundColor=[1 1 1];
heading('Suppression',1);
a=field('Strength',2,1.5,[0 Inf]);
m=field('Memory',3,0.4,[0 0.99]);
floorBox=field('Power floor',4,0.005,[0 1]);
heading('Noise-only pause',5);
left=field('Start (s)',6,2.1,[2 Inf]);
right=field('End (s)',7,2.8,[2 Inf]);
tip=uilabel(side,'Text','Keep the first 2 s speech-free. Choose a later pause for scoring.','WordWrap','on','FontColor',ink);
span(tip,8)
go=uibutton(side,'Text','Process audio','FontWeight','bold','FontSize',15,...
    'BackgroundColor',teal,'FontColor','white','ButtonPushedFcn',@process);
span(go,9)
heading('Pause reduction',10);
metric=uilabel(side,'Text','—','FontSize',26,'FontWeight','bold','FontColor',teal,'Tag','metric');
span(metric,11)
saveBtn=uibutton(side,'Text','Save cleaned WAV...','ButtonPushedFcn',@saveAudio);
span(saveBtn,12)
viewGrid=uigridlayout(body,[3 1],'RowHeight',{'1x','1x',40},'Padding',[10 8 10 10]);
viewGrid.BackgroundColor=[1 1 1];
ax1=uiaxes(viewGrid); ax2=uiaxes(viewGrid);
title(ax1,'Original'); title(ax2,'Processed')
bar=uigridlayout(viewGrid,[1 3],'Padding',[0 0 0 0]);
before=uibutton(bar,'Text','Play original','ButtonPushedFcn',@(~,~) listen(x));
after=uibutton(bar,'Text','Play processed','ButtonPushedFcn',@(~,~) listen(y));
uibutton(bar,'Text','Stop','ButtonPushedFcn',@halt);
status=uilabel(root,'Text','Open a WAV to begin.','FontColor',ink,'Tag','status');
before.Enable='off'; go.Enable='off'; invalidate();
if isfile(source), loadFile(source); else, status.Text='Open a WAV or generate the demo with Setup/makePractice.'; end

    function span(obj,row)
        obj.Layout.Row=row; obj.Layout.Column=[1 2];
    end
    function heading(label,row)
        h=uilabel(side,'Text',label,'FontWeight','bold','FontColor',ink,'FontSize',15);
        span(h,row)
    end
    function box=field(label,row,value,limits)
        h=uilabel(side,'Text',label,'FontColor',ink);
        h.Layout.Row=row; h.Layout.Column=1;
        box=uieditfield(side,'numeric','Value',value,'Limits',limits,'Tag',label,...
            'ValueChangedFcn',@invalidate);
        box.Layout.Row=row; box.Layout.Column=2;
    end
    function halt(varargin)
        if ~isempty(player), stop(player); player=[]; end
    end
    function closeLab(varargin)
        halt(); delete(fig)
    end
    function invalidate(varargin)
        halt(); y=[]; metric.Text='—'; after.Enable='off'; saveBtn.Enable='off';
        cla(ax2); title(ax2,'Processed  /  waiting for processing')
        delete(findall(ax1,'Tag','pauseLine'))
        if ~isempty(x), status.Text='Settings changed. Process audio to refresh the comparison.'; end
    end
    function browse(varargin)
        [name,path]=uigetfile('*.wav','Choose a recording');
        if ~isequal(name,0), loadFile(fullfile(path,name)); end
    end
    function loadFile(path)
        try
            [data,rate]=audioread(path);
            assert(rate>=1000 && size(data,1)>2*rate,'Choose a WAV longer than two seconds.')
            assert(all(isfinite(data(:,1))) && any(data(:,1)),'First channel is silent or invalid.')
            current=char(path); x=data(:,1); fs=rate;
            invalidate(); cla(ax1); title(ax1,'Original')
            [~,name,ext]=fileparts(current);
            fileLabel.Text=sprintf('%s%s   |   %.2f s   |   %d Hz   |   Channel 1',name,ext,length(x)/fs,fs);
            before.Enable='on'; go.Enable='on';
            left.Value=2.1; right.Value=2.8;
            if strcmpi(name,'room1') && length(x)/fs>=11
                left.Value=9; right.Value=11;
            end
            process();
        catch err
            status.Text=err.message;
        end
    end
    function process(varargin)
        invalidate();
        try
            bounds=[left.Value right.Value];
            assert(all(isfinite([a.Value bounds])) && bounds(2)<=numel(x)/fs && bounds(2)>bounds(1),...
                'Choose a pause inside the recording, with end after start.')
            idx=round(fs*bounds(1))+1:round(fs*bounds(2));
            assert(norm(x(idx))>0,'Choose a pause with measurable background sound.')
            status.Text='Processing...'; drawnow nocallbacks
            rule=@(p,b) noiseGain(p,b,a.Value,m.Value,floorBox.Value);
            [clean,P,t]=myFrame(x,fs,rule,false);
            assert(all(isfinite(clean)),'Invalid output. Check the input and settings.')
            [~,Q]=processFrames(clean,fs,@(p,b) ones(size(p)));
            peak=max(P(:));
            showPanel(ax1,P,t,peak,bounds,'Original')
            showPanel(ax2,Q,t,peak,bounds,'Processed')
            metric.Text=sprintf('%.2f dB',20*log10(norm(x(idx))/max(eps,norm(clean(idx)))));
            y=clean; after.Enable='on'; saveBtn.Enable='on';
            status.Text='Dashed lines mark the scoring interval. Verify it contains only noise. Both plots use the same input peak.';
        catch err
            status.Text=err.message;
        end
    end
    function showPanel(ax,p,t,peak,bounds,label)
        cla(ax)
        bins=1:(size(p,1)/2+1);
        imagesc(ax,t,(bins-1)*fs/size(p,1),10*log10(max(p(bins,:)/peak,eps)))
        ax.YDir='normal'; ylim(ax,[0 min(5000,fs/2)]); clim(ax,[-80 0])
        colormap(ax,parula(256)); cb=colorbar(ax); cb.Label.String='dB';
        title(ax,label); xlabel(ax,'Time (s)'); ylabel(ax,'Hz')
        xline(ax,bounds,'w--','Tag','pauseLine');
    end
    function listen(samples)
        halt()
        try
            player=audioplayer(samples/max([1;abs(x);abs(y)]),fs);
            play(player)
        catch err
            status.Text=err.message;
        end
    end
    function saveAudio(varargin)
        [name,path]=uiputfile('*.wav','Save processed audio','cleaned.wav');
        if isequal(name,0), return; end
        try
            target=fullfile(path,name);
            assert(~isfile(target),'Choose a new filename to keep existing recordings intact.')
            audiowrite(target,y/max(1,max(abs(y))/0.999),fs,'BitsPerSample',24)
            status.Text=['Saved ' target];
        catch err
            status.Text=err.message;
        end
    end
end
