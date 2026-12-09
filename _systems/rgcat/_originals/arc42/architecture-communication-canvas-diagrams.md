# Architecture Communication Canvas Diagrams

This file contains the two compact diagrams used for the Architecture Communication Canvas. They are intentionally short and visually simple so they can be rendered and cropped into the `Business Context` and `Components / Modules` boxes of the canvas.

## Business Context

```mermaid
%%{init: {"theme":"base","flowchart":{"curve":"basis","nodeSpacing":24,"rankSpacing":54,"htmlLabels":true,"padding":8},"themeVariables":{"background":"#ffffff","primaryColor":"#f3f4f6","primaryTextColor":"#111827","primaryBorderColor":"#4b5563","lineColor":"#4b5563","fontFamily":"Arial, sans-serif","fontSize":"16px"}}}%%
flowchart LR
    D["Geometry Datasets"] -->|"data"| R["<span style='padding:0 8px'>RGCAT</span>"]
    C["Config Files"] -->|"config"| R
    M["Model Checkpoints"] <-->|"load / save"| R
    U["Researcher"] -->|"starts, interprets"| R
    R -->|"results"| U
    R -->|"candidates"| W["DB Extension Workflow"]
    W -->|"measured extensions"| D

    classDef node fill:#f3f4f6,stroke:#4b5563,color:#111827,stroke-width:1.4px
    class D,C,M,R,U,W node
    linkStyle default stroke:#4b5563,stroke-width:1.5px
```

## Components / Modules

```mermaid
%%{init: {"theme":"base","flowchart":{"curve":"basis","nodeSpacing":54,"rankSpacing":46,"htmlLabels":true,"padding":10,"diagramPadding":44},"themeVariables":{"background":"#ffffff","primaryColor":"#f3f4f6","primaryTextColor":"#111827","primaryBorderColor":"#4b5563","lineColor":"#4b5563","fontFamily":"Arial, sans-serif","fontSize":"17px"}}}%%
flowchart LR
    P["pipeline"] --> I["ingestion"]
    P --> R["representation"]
    P --> C["clustering"]
    P --> E["evaluation"]
    P --> G["gap_analysis"]
    P --> U["utils"]
    C --> U
    E --> C
    E --> U
    G --> U
    I ~~~ R ~~~ C ~~~ E ~~~ G ~~~ U

    classDef node fill:#f3f4f6,stroke:#4b5563,color:#111827,stroke-width:1.4px
    class P,I,R,C,E,G,U node
    linkStyle default stroke:#4b5563,stroke-width:1.5px
```
