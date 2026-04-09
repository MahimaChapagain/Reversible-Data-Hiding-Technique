function [symbols, counts]=RLE_Encode(data)

data=data(:); %vector conversion
symbols=[];
counts=[];

current_symbol=data(1);
count=1;

for i=2:length(data)
    if data(i)==current_symbol
        count=count+1;
    else
        symbols=[symbols;current_symbol];
        counts=[counts;count];
        current_symbol=data(i);
        count=1;
    end
end

symbols=[symbols; current_symbol];
counts=[counts; count];
end
