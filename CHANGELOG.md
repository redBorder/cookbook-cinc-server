cookbook-cinc-server CHANGELOG
===============

## 2.1.4

  - Miguel Negrón
    - [85389f7] Merge pull request #13 from redBorder/improvement/#28026_cookbook_sbom_deps
  - manegron
    - [a73b214] Add the cookbook dependencies and the installed packages to the SBOM

## 2.1.3

  - Miguel Negrón
    - [8b7b4d5] Merge pull request #12 from redBorder/improvement/#28023_actions_node24
  - manegron
    - [eb77578] Update the pinned actions to their Node 24 versions

## 2.1.2

  - Miguel Negrón
    - [d15a497] Merge pull request #8 from redBorder/improvement/#27985_pin_ci_tools
  - manegron
    - [923200d] Pin the CI tools and restrict the workflow token

## 2.1.1

  - Miguel Negrón
    - [48a9f8b] Merge pull request #7 from redBorder/feature/sbom
  - manegron
    - [48a9f8b] Generate the SBOM and the vulnerability report of each release

## 2.1.0

  - Miguel Negrón
    - [b1e035a] Merge pull request #6 from redBorder/improvement/opensearch_heap_from_memory
  - manegron
    - [b1e035a] Merge pull request #6 from redBorder/improvement/opensearch_heap_from_memory
    - [302fd4a] Size the heap of the Chef server OpenSearch from its memory

## 2.0.0

  - Miguel Negrón
    - [660d408] Merge pull request #2 from redBorder/improvement/#27292_remove_consul
  - manegron
    - [660d408] Merge pull request #2 from redBorder/improvement/#27292_remove_consul
    - [9292a60] Merge branch 'development' into improvement/#27292_remove_consul
    - [ef0235e] Remove consul dependencies

## 1.1.0

  - Miguel Negrón
    - [cf04e0a] Merge pull request #4 from redBorder/bugfix/#27577_only_primary_erchef
  - manegron
    - [cf04e0a] Merge pull request #4 from redBorder/bugfix/#27577_only_primary_erchef
    - [033716e] Change nothing in nodes whose chef-server role is unknown
    - [c811a69] Only the chef-server primary runs erchef
