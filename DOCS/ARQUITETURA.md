# Arquitetura técnica

## Fluxo

```mermaid
flowchart TD
 A[Inicialização e privilégio administrativo] --> B[Criação de log da sessão]
 B --> C[Menu principal]
 C --> D[Universal Support Toolkit]
 C --> E[Windows Maintenance]
 C --> F[System and Network Diagnostics]
 C --> G[Abrir logs]
 D --> H[Ferramentas nativas e WinGet]
 E --> H
 F --> H
 H --> I[Registro de saída e códigos disponíveis]
 I --> C
```

O BAT é monolítico, utiliza labels e subrotinas `call :Nome`, `choice` para menus e confirmação, PowerShell para CIM/NetAdapter e ferramentas nativas para reparo e conectividade. `RunNative` registra saída e código; `Log` registra mensagens. `SystemDiag` é reutilizada pelo inventário e pela manutenção completa. `NetworkDiag` e `HttpDiag` são independentes e não fazem alterações de configuração.

## Dependências e limites

- CIM/WMI, Storage, NetAdapter e NetTCPIP: consultas locais, sujeitas a disponibilidade do sistema.
- DISM, SFC, CHKDSK, WinSAT, IE4UINIT, cleanmgr e dfrgui: ferramentas nativas; disponibilidade e comportamento podem variar.
- WinGet: pacotes e versões dependem da fonte disponível; checar IDs durante homologação.
- curl: explicitamente `--http1.1`, IPv4/IPv6 com `-4`/`-6`; não mede HTTP/3, throughput de vídeo nem jitter sob carga.
- O log reúne saídas de ferramentas com diferentes codificações; sua renderização precisa ser validada em Windows pt-BR.
- O diagnóstico DNS registra servidores e tempos curl, não compara resolvers diretamente.
- O BAT exige administrador, mas não solicita elevação automaticamente. O menu de manutenção completa continua para as etapas seguintes mesmo após alguns retornos não zero; revisão do log é indispensável.

## Evolução proposta

Separar inventário, manutenção e rede em módulos PowerShell, padronizar resultado/erro/tempo, gerar relatórios JSON sanitizados e adicionar testes unitários que não requerem alterações do sistema. Não há implementação dessas extensões nesta RC3.
