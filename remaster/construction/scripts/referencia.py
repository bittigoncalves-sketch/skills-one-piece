"""Cria uma cópia privada integral de uma referência autorizada, sem conversão."""
import argparse
from pathlib import Path
import shutil
import tempfile

def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("imagem", type=Path)
    args = cli.parse_args()
    origem = args.imagem.expanduser().resolve(strict=True)
    if not origem.is_file() or origem.suffix.lower() not in {".jpg", ".jpeg", ".webp", ".png"}:
        cli.error("Indique uma imagem local PNG, JPEG ou WebP.")
    pasta = Path(tempfile.mkdtemp(prefix="construction-ref-"))
    destino = pasta / ("referencia__full" + origem.suffix.lower())
    shutil.copyfile(origem, destino)
    print(destino)

if __name__ == "__main__":
    main()
