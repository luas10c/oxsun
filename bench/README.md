# Benchmark: `transform` (Zig) vs OxC vs SWC

Script reproduzível para comparar tempo mediano, throughput (MB/s) e pico de RSS em lotes reais de arquivos `.ts`/`.tsx` (foco em target **ES2020+**, sem downleveling ES2015–2019).

## Pré-requisitos

```bash
zig build -Doptimize=ReleaseFast
```

Para incluir OxC e SWC na comparação (opcional, sem alterar `package.json`):

```bash
npm i --no-save oxc-transform @swc/core
```

## Execução

```bash
node bench/run.mjs --max-files 500 --iterations 10 --warmup 2
```

Também é possível apontar para qualquer diretório real:

```bash
node bench/run.mjs --corpus /caminho/do/projeto/src --max-files 1000 --iterations 5
```
