# Segurança e privacidade — RC3

Pré-release sem auditoria de segurança completa ou assinatura digital. Não desative Smart App Control, SmartScreen, antivírus ou políticas de segurança para executar a ferramenta. O SHA-256 verifica integridade em relação ao artefato de referência; não certifica segurança ou autoria. Se houver bloqueio, encerre o teste e informe a versão e a mensagem sanitizada.

## Privilégios e efeitos

O BAT exige administrador. Execute somente em máquinas autorizadas. DISM/SFC podem modificar arquivos do sistema; CHKDSK /scan é uma verificação online NTFS; a limpeza de TEMP exclui arquivos e a manutenção completa combina operações reais após confirmação. Ferramentas abertas pelo menu podem permitir alterações manuais. WinGet pode instalar ou atualizar aplicativos de terceiros, inclusive AnyDesk (acesso remoto); avalie necessidade, licenças e autorização. Não inicie instalações/atualizações apenas para testar a aplicação em sua máquina principal.

A RC3 não automatiza desativação de antivírus ou firewall, alterações de DNS/MTU/IPv6/QUIC/offloads, resets de rede, remoção de aplicativos, atualização de BIOS/firmware ou reinicialização.

## Dados

Os logs locais em `%ProgramData%\AIT-Tools\Universal\Logs` podem conter hostname, usuário, endereços IP, DNS, processos e detalhes do equipamento. Não envie logs brutos, capturas de rede, tokens, credenciais, dados pessoais ou corporativos. Compartilhe somente evidências revisadas e sanitizadas. Os testes HTTPS contatam serviços externos; consulte o código e as políticas de rede antes de executá-los.

## Reporte

Para erros comuns, use Issues. Para vulnerabilidades, utilize a opção de reporte privado do GitHub quando estiver habilitada ou um contato privado confirmado com o mantenedor. Não publique detalhes exploráveis ou dados sensíveis em issues abertas.
