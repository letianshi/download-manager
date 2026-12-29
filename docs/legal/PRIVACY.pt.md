# Política de privacidade · Mac Download Manager

<!--nav-->

[Termos de uso](TERMS.pt.md) · [Mac Download Manager](../i18n/README.pt.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · [Italiano](PRIVACY.it.md) · **Português** · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

Data de entrada em vigor: 2026-12-30

## Em resumo

- O autor não recebe, coleta, vende nem compartilha seus dados.
- Não há contas, anúncios nem análise de uso, e o autor não mantém nenhum servidor.
- Seus downloads, histórico e ajustes ficam no seu Mac.
- O app só se conecta aos sites de onde você baixa e aos serviços que você decide usar.

Esta política se aplica ao Mac Download Manager (“o app”) e à sua extensão para o navegador.

## 1. O que fica no seu Mac

- Downloads, links, endereços das páginas de origem, ajustes, arquivos incompletos, assinaturas, plug-ins e as identidades dos servidores SFTP. Eles ficam na pasta Library/Application Support/FluxLocal até você apagá-los.
- As contas que você salva em Opções → Logins de sites. As senhas ficam nas Chaves do macOS e são usadas apenas nos sites que você escolheu. O nome de usuário e a senha informados para um único download ficam só na memória, até você sair do app.
- As senhas de arquivos compactados que você salva. Só a sua conta do Mac consegue ler esse arquivo, mas ele não é criptografado.
- Estatísticas: quanto foi concluído por dia em cada site, por até 400 dias. Você pode limpá-las na página delas.
- A fala usada para legendas. Ela é reconhecida no seu Mac e nunca é enviada. O macOS pode baixar um modelo de fala da Apple.
- Cópias dos ajustes, salvas apenas onde você escolher. Elas listam suas assinaturas, regras de sites e pastas, então trate-as como privadas.
- A área de transferência só é lida se você ativar “Observar a área de transferência em busca de links”.
- Se você escolher um atalho para rodar após cada download, ele recebe o arquivo concluído.

## 2. Extensão do navegador

Para encontrar vídeos e assumir downloads, a extensão precisa de acesso às páginas que você abre no Chrome ou em outro navegador baseado em Chromium.

- Ela lê endereços de vídeo, qualidades, títulos e tipos de resposta para mostrar o botão de download.
- Ela passa ao app no seu Mac o link, o nome do arquivo, o tamanho, o endereço da página de origem ou o conteúdo do que você decide baixar.
- Para arquivos que exigem login, ela deixa o navegador buscá-los com a sua sessão atual. Ela não lê nem guarda cookies ou senhas.
- Ela guarda ajustes, como a posição do botão, e um número aleatório usado para retomar downloads.

A extensão não envia nada disso ao autor, não usa para publicidade e não vende. Ela segue os requisitos de uso limitado da política de dados do usuário da Chrome Web Store. “Copiar diagnóstico” apenas copia para a área de transferência a versão da extensão, a hora, o nome do site e o estado do player, sem links completos. Você decide se quer compartilhar.

## 3. Sites de onde você baixa

- O app se conecta diretamente ao site que hospeda o arquivo ou vídeo e aos servidores de conteúdo dele. Eles podem ver seu endereço IP e, às vezes, o endereço da página de origem, como quando você usa um navegador. Eles podem estar em outros países, e valem as políticas de privacidade deles.
- Se você configurar um proxy, os downloads de arquivos comuns passam por ele. Vídeos, o capturador de sites, listas de arquivos, assinaturas, plug-ins, SFTP e BitTorrent não o usam.

## 4. BitTorrent

- **Com o BitTorrent, outras pessoas podem ver seu endereço IP e o que você está baixando.** Para um torrent ou link magnético, o app se conecta aos trackers dele, a pessoas que compartilham o mesmo conteúdo e à rede pública do BitTorrent (DHT), na qual entra por meio de dht.transmissionbt.com.
- Torrents privados não usam DHT. Os endereços DHT recentes ficam na pasta FluxLocal. Se você escolher continuar compartilhando, um torrent concluído continua sendo enviado até atingir a proporção que você escolheu, por até 24 horas ou até você sair. Se você nunca usar torrents nem links magnéticos, nenhuma dessas conexões é feita.

## 5. Serviços que você decide usar

- Ao escolher arquivos de um link, a lista de arquivos é pedida ao GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain ou ao servidor que você informou.
- Ao remover trechos de patrocínio, os quatro primeiros caracteres de uma impressão digital (SHA-256) do ID do vídeo do YouTube são enviados a sponsor.ajay.app. O app identifica o seu vídeo no seu Mac.
- As assinaturas consultam cada endereço que você assinou uma vez por hora enquanto o app está aberto.
- Se você ativar a lista pública de trackers, ela é baixada do GitHub uma vez por dia. Torrents privados não a usam.
- Se você ativar a verificação de versão, o app pergunta ao GitHub o número da versão mais recente uma vez por dia.
- Os plug-ins podem se conectar aos sites que declaram. O app mostra esses sites antes de você adicionar um plug-in.

## 6. Telefone, linha de comando e assistentes de IA

- Tudo isso vem desativado. A linha de comando e a interface aria2 só funcionam neste Mac. O seu Mac oferece a página do telefone à sua rede local, sem passar por nenhum outro servidor.
- Os pedidos do telefone são assinados, mas não criptografados, então outras pessoas na mesma rede podem ver nomes de arquivos e links. As chaves ficam na pasta FluxLocal, e você pode revogar todos os telefones a qualquer momento.
- Um assistente de IA que você conectar pode ver sua lista de downloads. A política de privacidade do provedor dele vale para o que ele fizer com ela.

## 7. Seus direitos

- As leis de privacidade lhe dão direitos sobre seus dados pessoais, como ver, corrigir, apagar e transferir esses dados ou se opor ao uso ou à venda deles. Exemplos são o GDPR na União Europeia e no Reino Unido, a CCPA na Califórnia, a LGPD no Brasil, a PIPL na China, a APPI no Japão, a PIPA na Coreia do Sul e a lei DPDP na Índia.
- O autor não tem dados sobre você e não toma decisões automatizadas sobre você. Você pode ver, alterar, copiar e apagar tudo por conta própria no seu Mac, sem pedir a ninguém. Também não são coletados dados de crianças.
- Para dados guardados por um site ou serviço que você usou, fale com esse site ou serviço. Você também pode reclamar à autoridade de proteção de dados do lugar onde vive.

## 8. Como apagar seus dados

1. Remova as contas salvas em Opções → Logins de sites. As senhas delas nas Chaves são apagadas junto.
2. Remova a extensão na página de extensões do navegador.
3. Saia do app e apague-o. Depois apague a pasta FluxLocal.

Os arquivos que você baixou não são afetados.

## 9. GitHub e mudanças

- Se você baixar o app do GitHub ou escrever para o projeto lá, vale a política de privacidade do GitHub. O que você publica lá é público, então não inclua links privados nem senhas.
- Se esta política mudar de forma relevante, a nova versão do app pedirá que você a leia de novo. Se uma tradução divergir do texto em inglês, vale o texto em inglês, a menos que a lei do lugar onde você vive diga outra coisa.
