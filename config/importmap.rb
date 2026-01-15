# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin "mermaid", to: "https://cdn.jsdelivr.net/npm/mermaid@10/dist/mermaid.esm.min.mjs"

# Cytoscape.js для интерактивных графов дорожных карт (Roadmaps)
pin "cytoscape", to: "https://cdn.jsdelivr.net/npm/cytoscape@3.28.1/dist/cytoscape.esm.min.js"
pin "dagre", to: "https://cdn.jsdelivr.net/npm/dagre@0.8.5/dist/dagre.min.js"
pin "cytoscape-dagre", to: "https://cdn.jsdelivr.net/npm/cytoscape-dagre@2.5.0/cytoscape-dagre.js"
pin "trix"
pin "@rails/actiontext", to: "actiontext.esm.js"

# Flowbite - UI компоненты с поддержкой Turbo (turbo:load вместо load)
pin "flowbite", to: "https://cdn.jsdelivr.net/npm/flowbite@4.0.1/dist/flowbite.turbo.min.js"

