"""Sample HSV saturation from actual EXE screenshots inside projected opaque art.

No image or shader is modified. Exclude translucent edges and very dark pixels;
compare subjects with the same three neighboring product actors on the same map.
"""
from pathlib import Path
import json
import numpy as np
from PIL import Image
from measure_v131_capture_aspect import matrix

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT/'tmp/v131_redraw/final'


def main():
    rows = json.loads((OUT/'color-samples.json').read_text(encoding='utf-8'))
    results = []
    for row in rows:
        screenshot = np.array(Image.open(OUT/('color-'+row['subject']+'.png')).convert('RGB'))/255.0
        actors = []
        for actor in row['actors']:
            x,y,w,h = map(int,actor['region'])
            sheet = Image.open(ROOT/actor['sheet'].removeprefix('res://')).convert('RGBA')
            alpha = np.array(sheet.crop((x,y,x+w,y+h)))[:,:,3]
            ys,xs = np.nonzero(alpha>=224)
            points = np.column_stack((xs+.5,ys+.5,np.ones(xs.size)))
            if actor['centered']:
                points[:,:2] -= [w/2,h/2]
            if actor['flip_h']:points[:,0] *= -1
            if actor['flip_v']:points[:,1] *= -1
            points[:,:2] += actor['offset']
            transform = matrix(actor['stretch']) @ matrix(actor['canvas'])
            mapped = points @ transform.T
            mapped[:,:2] *= [screenshot.shape[1]/row['raw'][0],screenshot.shape[0]/row['raw'][1]]
            coords = np.unique(np.floor(mapped[:,:2]).astype(int),axis=0)
            inside=(coords[:,0]>=0)&(coords[:,0]<screenshot.shape[1])&(coords[:,1]>=0)&(coords[:,1]<screenshot.shape[0])
            coords=coords[inside]
            pixels=screenshot[coords[:,1],coords[:,0]]
            hi=pixels.max(axis=1);lo=pixels.min(axis=1)
            saturation=(hi-lo)/np.maximum(hi,1e-9)
            saturation=saturation[hi>=.15]
            assert len(saturation)>100,actor['id']
            actors.append({'id':actor['id'],'screen_pixels':len(saturation),
                'median_s_percent':round(float(np.median(saturation))*100,3),
                'p90_s_percent':round(float(np.quantile(saturation,.9))*100,3)})
        subject=next(a for a in actors if a['id']==row['subject'])
        peers=[a['median_s_percent'] for a in actors if a['id']!=row['subject']]
        peer_median=float(np.median(peers))
        results.append({'subject':row['subject'],'actors':actors,
            'peer_median_s_percent':peer_median,
            'subject_minus_peers_percentage_points':round(subject['median_s_percent']-peer_median,3),
            'subject_to_peers_ratio':round(subject['median_s_percent']/peer_median,4)})
    result={'method':'actual EXE RGB -> HSV S; projected source alpha>=224; V>=0.15; idle SE frame0',
            'color_filter_changes':0,'results':results}
    (OUT/'color-metrics.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(result,ensure_ascii=False))


if __name__=='__main__':main()
