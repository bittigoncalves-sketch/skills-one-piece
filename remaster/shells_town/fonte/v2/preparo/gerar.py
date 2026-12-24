"""Hunyuan3D 2.1 (forma) em RTX 3050 6 GB: pesos por mmap e blocos do DiT trocados para a GPU."""
import sys, types, time, gc, argparse
sys.path.insert(0, '/home/gabriel-bitti/dev/ferramentas/hunyuan-forma/repo/hy3dshape')
for n in ('pymeshlab',):
    sys.modules[n] = types.ModuleType(n); sys.modules[n].MeshSet = sys.modules[n].Mesh = object
import torch, yaml, numpy as np
from PIL import Image
from hy3dshape.pipelines import instantiate_from_config
B = '/home/gabriel-bitti/dev/AI_3D/Models/Hunyuan3D-2.1/'
ap = argparse.ArgumentParser(); ap.add_argument('pares', nargs='+'); ap.add_argument('--passos', type=int, default=40)
ap.add_argument('--octree', type=int, default=384); ap.add_argument('--guia', type=float, default=5.0); ap.add_argument('--semente', type=int, default=42)
a = ap.parse_args()
dev = torch.device('cuda')
cfg = yaml.safe_load(open(B + 'hunyuan3d-dit-v2-1/config.yaml'))
ck = torch.load(B + 'hunyuan3d-dit-v2-1/model.fp16.ckpt', map_location='cpu', mmap=True, weights_only=True)
def monta(chave, peso):
    with torch.device('meta'):
        m = instantiate_from_config(cfg[chave])
    r = m.load_state_dict(peso, strict=False, assign=True)
    falta = [k for k, v in list(m.named_parameters()) + list(m.named_buffers()) if v.is_meta]
    print(chave, 'faltando', len(r.missing_keys), 'extra', len(r.unexpected_keys), 'meta', falta[:5], flush=True)
    return m.eval()
proc = instantiate_from_config(cfg['image_processor'])
sched_cfg = cfg['scheduler']

# 1) condicionamento (DINOv2-L) sozinho na GPU
with torch.device('cpu'):
    cond_m = instantiate_from_config(cfg['conditioner'])
cond_m.load_state_dict(ck['conditioner'], assign=True)
cond_m.to(dev, torch.float16).eval()
conds = []
for par in a.pares:
    ent, sai = par.split(':')
    d = proc(Image.open(ent).convert('RGBA'))
    img = d.pop('image').to(dev, torch.float16)
    d = {k: (v.to(dev) if torch.is_tensor(v) else v) for k, v in d.items()}
    with torch.inference_mode():
        c = cond_m(image=img)
        u = cond_m.unconditional_embedding(1)
    conds.append((sai, {k: torch.cat([c[k], u[k].to(c[k])], 0) for k in c}))
del cond_m; gc.collect(); torch.cuda.empty_cache()

# 2) DiT com troca de blocos
dit = monta('model', ck['model'])
def tam(m): return sum(p.numel() * p.element_size() for p in m.parameters())
for n, f in dit.named_children():
    if n != 'blocks': f.to(dev)
livre = torch.cuda.mem_get_info()[0]
orc, usado, fixos = livre - 1.7e9, 0, 0
for b in dit.blocks:
    if usado + tam(b) < orc:
        b.to(dev); usado += tam(b); fixos += 1
    else:
        guard = {}
        def entra(mod, args, guard=guard):
            for k, p in mod.named_parameters():
                guard[k] = p.data
                p.data = p.data.to(dev, non_blocking=True)
        def sai_(mod, args, out, guard=guard):
            for k, p in mod.named_parameters():
                p.data = guard[k]
        b.register_forward_pre_hook(entra); b.register_forward_hook(sai_)
print('blocos fixos na GPU', fixos, '/', len(dit.blocks), 'livre', livre / 1e9, flush=True)
lat = []
for sai, cond in conds:
    sch = instantiate_from_config(sched_cfg)
    sch.set_timesteps(sigmas=np.linspace(0, 1, a.passos), device=dev)
    g = torch.Generator(dev).manual_seed(a.semente)
    x = torch.randn((1, 4096, 64), generator=g, device=dev, dtype=torch.float16)
    t0 = time.time()
    with torch.inference_mode():
        for i, t in enumerate(sch.timesteps):
            ts = t.expand(2).to(x.dtype) / sch.config.num_train_timesteps
            n = dit(torch.cat([x] * 2), ts, cond)
            nc, nu = n.chunk(2)
            n = nu + a.guia * (nc - nu)
            x = sch.step(n, t, x).prev_sample
            if i % 5 == 0: print(sai, 'passo', i, round(time.time() - t0, 1), 's', flush=True)
    lat.append((sai, x.cpu()))
del dit, conds; gc.collect(); torch.cuda.empty_cache()

# 3) VAE -> malha
with torch.device('cpu'):
    vcfg = yaml.safe_load(open(B + 'hunyuan3d-vae-v2-1/config.yaml'))
vk = torch.load(B + 'hunyuan3d-vae-v2-1/model.fp16.ckpt', map_location='cpu', weights_only=True)
vae = instantiate_from_config(cfg['vae']); r = vae.load_state_dict(ck['vae'] if 'vae' in ck else vk, strict=False)
vae.to(dev, torch.float16).eval()
import trimesh
from hy3dshape.models.autoencoders.surface_extractors import MCSurfaceExtractor
vae.surface_extractor = MCSurfaceExtractor()
for sai, x in lat:
    with torch.inference_mode():
        z = x.to(dev) / vae.scale_factor
        z = vae(z)
        out = vae.latents2mesh(z, bounds=1.01, mc_level=0.0, num_chunks=20000, octree_resolution=a.octree, enable_pbar=False)
    m = out[0]
    t = trimesh.Trimesh(m.mesh_v, m.mesh_f[:, ::-1])
    partes = t.split(only_watertight=False)
    partes = [p for p in partes if len(p.faces) > 400]
    t = trimesh.util.concatenate(partes)
    t.export(sai)
    print('gravado', sai, len(t.vertices), len(t.faces), len(partes), t.bounds.tolist(), flush=True)
