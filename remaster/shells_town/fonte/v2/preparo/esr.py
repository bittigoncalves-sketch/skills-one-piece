import torch, torch.nn as nn, torch.nn.functional as F, numpy as np
from PIL import Image
class D(nn.Module):
    def __init__(s, nf=64, gc=32):
        super().__init__()
        for i in range(5): setattr(s, f'conv{i+1}', nn.Conv2d(nf + i*gc, gc if i < 4 else nf, 3, 1, 1))
    def forward(s, x):
        xs = [x]
        for i in range(4): xs.append(F.leaky_relu(getattr(s, f'conv{i+1}')(torch.cat(xs, 1)), .2))
        return x + .2 * s.conv5(torch.cat(xs, 1))
class R(nn.Module):
    def __init__(s): super().__init__(); s.rdb1, s.rdb2, s.rdb3 = D(), D(), D()
    def forward(s, x): return x + .2 * s.rdb3(s.rdb2(s.rdb1(x)))
class Net(nn.Module):
    def __init__(s):
        super().__init__()
        c = lambda a, b: nn.Conv2d(a, b, 3, 1, 1)
        s.conv_first = c(3, 64); s.body = nn.Sequential(*[R() for _ in range(23)])
        s.conv_body = c(64, 64); s.conv_up1 = c(64, 64); s.conv_up2 = c(64, 64); s.conv_hr = c(64, 64); s.conv_last = c(64, 3)
    def forward(s, x):
        f = s.conv_first(x); f = f + s.conv_body(s.body(f))
        for u in (s.conv_up1, s.conv_up2): f = F.leaky_relu(u(F.interpolate(f, scale_factor=2, mode='nearest')), .2)
        return s.conv_last(F.leaky_relu(s.conv_hr(f), .2))
sd = torch.load('/home/gabriel-bitti/dev/AI_3D/Models/RealESRGAN/RealESRGAN_x4plus.pth', map_location='cpu', weights_only=True)
m = Net(); m.load_state_dict(sd.get('params_ema', sd.get('params', sd))); m.half().cuda().eval()
a = torch.from_numpy(np.array(Image.open('../pers__full.png').convert('RGB'))).permute(2, 0, 1)[None].float() / 255
H, W = a.shape[-2:]; out = torch.zeros(1, 3, H*4, W*4)
T, P = 192, 16
for y in range(0, H, T):
    for x in range(0, W, T):
        y0, x0, y1, x1 = max(0, y-P), max(0, x-P), min(H, y+T+P), min(W, x+T+P)
        with torch.inference_mode(): o = m(a[..., y0:y1, x0:x1].half().cuda()).float().cpu()
        h, w = min(T, H-y), min(T, W-x)
        out[..., y*4:(y+h)*4, x*4:(x+w)*4] = o[..., (y-y0)*4:(y-y0+h)*4, (x-x0)*4:(x-x0+w)*4]
Image.fromarray((out[0].clamp(0, 1).permute(1, 2, 0).numpy()*255).round().astype(np.uint8)).resize((W*3, H*3), Image.LANCZOS).save('arte3x.png')
