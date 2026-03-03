load('mycolor.mat')
% load('A_betaResampled.mat')
% load('B_betaResampled.mat')

nFiles = 16;  % 文件数量
nsession=7;
nbands=2;
band_limit=[13,20; 20,30];
chan_pick=[10,28,48];
chan_name=['Fz'; 'Cz'; 'Pz'];
bands_name={'Low Beta'; 'High Beta'};
session_name=['s1'; 's2'; 's3'; 's4'; 's5'; 's6'; 's7'];
minLength = 1000;


for sess=1:nsession
for chann=1:length(chan_pick)
    for bands=1:nbands

%         meanEEGpower(sess,chann,:,bands)=mean(A_betaResampled(sess,:,chann,:,bands),2);
        meanEEGpower(sess,chann,:,bands)=mean(B_betaResampled(sess,:,chann,:,bands),2);
       
    end
end
end


for chann=1:length(chan_pick)
    for bands=1:nbands
    
    meanpower=reshape(meanEEGpower(:,chann,:,bands),nsession,minLength);

    figure;
    imagesc(meanpower)
    colorbar;  % 显示颜色�?
    colormap(mycolor)
    caxis([-2, 6]);    
%     caxis([0, 30]);

    xlabel('Landing process');
    xticks([0 minLength])
    xticklabels({'0%' '100%'})

%     set(gca, 'YDir', 'reverse')
    ylabel('Sessions');
    yticks([1,2,3,4,5,6,7])
    yticklabels({ 's1' 's2' 's3' 's4' 's5' 's6' 's7'})
    box off

        title(char(cell2mat([chan_name(chann,:)  bands_name(bands,:)])));
%         filename1=['A_' chan_name(chann,:)  bands_name(bands,:) '_timefreq' '.fig'];
%         filename2=['A_' chan_name(chann,:)  bands_name(bands,:) '_timefreq' '.tif'];
        filename1=['B_' chan_name(chann,:)  bands_name(bands,:) '_timefreq' '.fig'];
        filename2=['B_' chan_name(chann,:)  bands_name(bands,:) '_timefreq' '.tif'];

        saveas(gcf,char(cell2mat(filename1)));
        saveas(gcf,char(cell2mat(filename2)));
    end
end