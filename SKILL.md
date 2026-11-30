---
name: notion-sdk
description: "Call the Notion Pages and Databases API through its generated SDK in C, Go, JavaScript, Lua, PHP, Python, Ruby, TypeScript: build a client, test offline with the mock client, and use its entities (Database, Page). Use when writing or changing code that calls this API."
---

# Notion SDK

Create, read, and update Notion pages and databases.

## Set up

- C (`c/`): install it from the release tag at https://github.com/voxgig-sdk/notion-sdk/tags. The test client is `test_sdk(NULL, NULL)`.
- Go (`go/`): install it with `go get github.com/voxgig-sdk/notion-sdk/go@latest`. The test client is `sdk.Test()`.
- JavaScript (`js/`): install it from the release tag at https://github.com/voxgig-sdk/notion-sdk/tags. The test client is `NotionSDK.test()`.
- Lua (`lua/`): install it from the release tag at https://github.com/voxgig-sdk/notion-sdk/tags. The test client is `sdk.test()`.
- PHP (`php/`): install it from the release tag at https://github.com/voxgig-sdk/notion-sdk/tags. The test client is `NotionSDK::test()`.
- Python (`py/`): install it from the release tag at https://github.com/voxgig-sdk/notion-sdk/tags. The test client is `NotionSDK.test()`.
- Ruby (`rb/`): install it from the release tag at https://github.com/voxgig-sdk/notion-sdk/tags. The test client is `NotionSDK.test`.
- TypeScript (`ts/`): install it from the release tag at https://github.com/voxgig-sdk/notion-sdk/tags. The test client is `NotionSDK.test()`.

## Rules

- Every entity operation returns the entity, not plain data: the record
  is read through the entity's data accessor.
- The test client answers from an in-memory mock, with no network and no
  credentials, so a first test needs neither.
- The client's direct method sends a request to a route no entity
  covers, and its prepare method builds the request without sending it.

## Entities

### Database

| Operation | Method | Route |
| --- | --- | --- |
| `load` | GET | `/databases/{id}` |
| `create` | POST | `/databases` |
| `update` | PATCH | `/databases/{id}` |

### Page

| Operation | Method | Route |
| --- | --- | --- |
| `load` | GET | `/pages/{id}` |
| `create` | POST | `/pages` |
| `update` | PATCH | `/pages/{id}` |

## Reference

Each language directory holds its own README.md, REFERENCE.md and SKILL.md.
