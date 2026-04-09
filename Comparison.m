function Comparison()
images= {'Baboon', 'Lena', 'Tiffany','Airplane','Man'};

puteaux=[0.838 0.977 0.993 0.962 0.981 ];
puyang= [0.372 1.156 1.539  1.468 1.152 ];
yi=[0.462 2.014 2.134 2.457 1.7920 ];
proposed_method=[1.0658 2.5834 2.8242 3.0303 2.3492];

data=[puteaux; puyang; yi; proposed_method]';
figure
b=bar(data,'grouped');
b(1).FaceColor=[0.8 0.8 0.8];
b(2).FaceColor=[0.6 0.6 0.8];
b(3).FaceColor=[0.2 0.5 0.8];
b(4).FaceColor=[0.02 0.3 0.5];

set(gca, 'XTickLabel',images)
xlabel('Test Images')
ylabel('Embedding rate(bpp)')
legend('Puteaux et al.',' puyang et al.',' yi et al. ','Proposed Method')

grid on
box on

for i = 1:length(b)
    
    xt = b(i).XEndPoints;
    yt = b(i).YEndPoints;
    
    labels = string(round(yt,4));
    
    text(xt,yt,labels,'HorizontalAlignment','center',...
        'VerticalAlignment','bottom','FontSize',8);
end

set(gca,'FontSize',12)

end