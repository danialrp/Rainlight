"""Median across the three executions of each version, per scene."""
import statistics,sys,csv
from pathlib import Path
out=Path(sys.argv[1])
def parse(key,n):
    lines=(out/f'{key}{n}.log').read_text().splitlines()
    assert "3456 2234" in lines[0]
    return {item[0]:dict(zip(item[1::2],map(float,item[2::2]))) for line in lines[1:] if (item:=line.split())}
samples=[[parse(key,i) for i in range(1,4)] for key in ('before','final')]
with (out/'measurements.csv').open('w') as f:
    write=csv.writer(f).writerow
    write(['scene','metric','before','after','change_percent'])
    for scene in samples[0][0]:
        for key in ['gpu_ms','p95','submit_us','allocated_bytes']:
            x,y=[statistics.median(test[scene][key] for test in group) for group in samples]
            write([scene,key,round(x,3),round(y,3),round(100*(y/x-1),2)])
