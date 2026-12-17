X='"torso/torso-vshape-incr.target":0.4,"torso/torso-muscle-pectoral-incr.target":0.3,"torso/torso-scale-horiz-incr.target":0.12'
python3 export.py "{\"g\":\"male\",\"body\":\"female\",\"w\":{\"averageweight\":1},\"m\":\"averagemuscle\",\"a\":\"young\",\"extra\":{$X}}" mh_m.bin | tail -1
python3 export.py "{\"g\":\"male\",\"body\":\"female\",\"w\":{\"maxweight\":1.5},\"m\":\"averagemuscle\",\"a\":\"young\",\"extra\":{$X,\"stomach/stomach-pregnant-incr.target\":0.45,\"stomach/stomach-tone-decr.target\":0.5}}" mh_m_heavy.bin | tail -1
python3 export.py "{\"g\":\"male\",\"body\":\"female\",\"w\":{\"minweight\":1},\"m\":\"averagemuscle\",\"a\":\"young\",\"extra\":{$X}}" mh_m_slim.bin | tail -1
python3 export.py '{"g":"female","w":{"averageweight":1},"m":"averagemuscle","a":"young"}' mh_f.bin | tail -1
python3 export.py '{"g":"female","w":{"maxweight":1.5},"m":"averagemuscle","a":"young","extra":{"stomach/stomach-pregnant-incr.target":0.3,"stomach/stomach-tone-decr.target":0.5}}' mh_f_heavy.bin | tail -1
python3 export.py '{"g":"female","w":{"minweight":1},"m":"averagemuscle","a":"young"}' mh_f_slim.bin | tail -1
