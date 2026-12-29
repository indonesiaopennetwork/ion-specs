## Introduction

This brief note gives a overview of this repository structure. On purpose this does not go very deep. Some folders which have further structure will explain it in their README.md file.


```
docs                      - Contains documents related to spec and its evolution
  |- developer-reference  - Documents for developers who use the specs to build Apps. 
  |- OPA                  - Documents related to Open Policy Agent (Rego rules)
  |- releases             - Release specific documents such as changelog, breaking changes, errata etc. 
  |- spec-governance      - Rules that govern spec structure and evolution
  |- temp                 - Temporary files such as AI session handoff, migration progress etc. Mostly internal to spec developers
errors                    - Describes errors exchanged over network (reffered to in specs)
flows                     - Contains flows and examples in the various patterns and variants in different sectors. 
policies                  - Details on the different policies available in ION (referred to in specs)
releases                  - The core spec documents organized in releases. Contains core spec, common, vendored and extension objects
  release(n)
    |- schema             - OpenAPI and JSON Schema files
    |- rules              - Rego rules files
tools                     - Internal tools for schema developers 
```

Notes:
1. This document gives the structure currently. In some of the already published releases the structure might be a little different
