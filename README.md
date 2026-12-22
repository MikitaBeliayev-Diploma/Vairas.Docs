# Vairas API reference (GitHub Pages)

This branch holds the static site published at https://mikitabeliayev-diploma.github.io/Vairas.Docs/.

- `index.html` — [Scalar API Reference](https://github.com/scalar/scalar) over the OpenAPI 3.1 documents in `openapi/` and the AsyncAPI 3.0 documents in `asyncapi/`.
- `mcp.html` — tool catalogue of the MCP Server, generated from the contracts in `mcp/`.
- `build.py` — generates both pages.

The contracts are copies: `openapi/` and `asyncapi/` come from `Communication/Api` and `Communication/Async Api` of the `main` branch of this repository, `mcp/` from `api/` of the `main` branch of Vairas.McpServer. To refresh the site, copy the current files into these folders and run

```
python build.py <docs-commit> <mcp-commit> --asyncapi
```

Requests cannot be sent from the page: the API gateway of the deployed system accepts browser calls only from the application's own origin.
