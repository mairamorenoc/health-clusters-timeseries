# ClusterFlow Brasil | OCS/ICICT/Fiocruz

![R](https://img.shields.io/badge/R-Data%20Science-blue)
<img src="https://img.shields.io/badge/R-Shiny-blue"/>
<img src="https://img.shields.io/badge/Leaflet-Maps-green"/>

Plataforma web que permite explorar, por meio de mapas animados, series temporais de clusters espaciais e áreas de maior risco (hotspots) relacionadas a indicadores de clima e saúde no Brasil. 

<p align="center">
  <img src="docs/images/painel-animated-LISA.png" width="900">
</p>

---

## 📁 Estrutura do Projeto

```
health-clusters-timeseries/
├── ui.R                # Responsável por definir a interface do usuário e a lógica do servidor
├── server.R            # Responsável pela lógica do servidor
├── db_indx.sqlite      # Banco de dados reduzido para testes locais (não versionado) 

```
---

## ⚙️ Requisitos

- **R** ≥ 4.2
- **RStudio** 
- Pacotes R (instalados automaticamente via `setup.R`):
  - `shiny`, `shinydashboard`, `RSQLite`
  - `DBI`, `leaflet`, `dplyr`
  - `sf`, `rgeoda`, `shinyWidgets`

---

## 🌐 Acesso ao Dashboard
Uma demo pública da plataforma está disponível online, no seguinte link: 
[https://mmcas.shinyapps.io/demo_v01/](https://mmcas.shinyapps.io/demo_v01/)

---

## ▶️ Como Executar

### 1. Baixar e descompactar o banco de dados

Baixe o projeto manualmente em: https://github.com/mairamorenoc/health-clusters-timeseries

### 2. Iniciar o app localmente

```r
shiny::runApp()
```

Ou clique em **Run App** no RStudio.

---

## 📂 Abas da plataforma

| Aba | Descrição |
|-----|-----------|
| **Mapas** | Mapas animados que mostram os clusters e as áreas geográficas com maior risco para o indicador analisado ao longo dos anos |
| **Sobre a plataforma** | Informações sobre a fonte e tratamento dos dados, metodologia estatística, entre outros |

---

## 🔄 Fluxo de Dados

A plataforma utiliza dados coletados do [Painel de Informações do Observatório de Clima e Saúde (Icict/Fiocruz)](https://climaesaude.icict.fiocruz.br).

---

## 🧱 Arquitetura do Projeto

### Dashboard (Frontend)
- Desenvolvido em **R Shiny**
- Responsável pela interface do usuário, pela reatividade e pelas visualizações de dados.

---

## 📊 Metodologia Estatística

A identificação de clusters espaciais é realizada com base no Indicador Local de Autocorrelação Espacial (Anselin, 1995), conhecido como **estatística LISA**. Essa abordagem permite identificar agrupamentos de municípios contíguos que apresentam padrões estatisticamente semelhantes em relação aos indicadores de clima e saúde analisados, evidenciando áreas com maior ou menor concentração de risco.

---

## 💡 Melhorias Futuras
- Implantação em produção
- Otimização de desempenho para grandes conjuntos de dados
- Sistema de alerta para clusters detectados
- Inclusão de mais doenças e variáveis ​​climáticas

---

## 📩 Contato

  **Maira Alejandra Moreno**  
  [![GitHub](https://img.shields.io/badge/GitHub-Perfil-181717?style=for-the-badge&logo=github)](https://github.com/mairamorenoc)
  [maira.moreno@fiocruz.br](mailto:maira.moreno@fiocruz.br)