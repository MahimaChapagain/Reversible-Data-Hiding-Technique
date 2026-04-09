function decoded = RLE_Decode(encoded)

decoded = [];

for i = 1:size(encoded,1)
    
    value = encoded(i,1);
    count = encoded(i,2);
    
    decoded = [decoded; repmat(value,count,1)];
    
end

end