# Notion SDK configuration


# The sekreto plugin DEFINITIONS the model selected per feature, imported
# above by name from the modules the catalogue's active `plugin.def`
# entries declare. Handed to each feature (secrets builds its Sekreto
# with them): a provider kind not listed here is unknown to that SDK.
FEATURE_PLUGINS = {
}


_shared_config = None


def shared_config():
    """Return the process-wide config, built once on first use.

    The SDK reads the config on every request and never writes to it, so one
    instance is shared by every client rather than rebuilt per client.

    The returned dict is shared: treat it as read-only. Callers that need to
    mutate should use make_config, which always returns a fresh copy.
    """
    global _shared_config
    if _shared_config is None:
        _shared_config = make_config()
    return _shared_config


def make_config():
    """Build a fresh, fully materialised config dict.

    Every call rebuilds the whole structure, so prefer shared_config unless
    you need a private copy you intend to mutate.
    """
    return {
        "main": {
            "name": "Notion",
            "slug": "notion",
            "version": "0.0.1",
            "target": "py",
        },
        "feature": {
            "debug": {
        "options": {
          "active": False,
          "max": 100,
          "redact": [
            "authorization",
            "cookie",
            "set-cookie",
            "api-key",
            "apikey",
            "x-api-key",
            "idempotency-key",
          ],
        },
        "optspec": {
          "now": "`$FUNCTION`",
          "onEntry": "`$FUNCTION`",
        },
        "strict": True,
        "transport": "none",
      },
            "idempotency": {
        "options": {
          "active": False,
          "header": "Idempotency-Key",
          "methods": [
            "POST",
            "PUT",
            "PATCH",
            "DELETE",
          ],
          "ops": [
            "create",
            "update",
            "remove",
          ],
        },
        "optspec": {
          "keygen": "`$FUNCTION`",
        },
        "strict": True,
        "transport": "none",
      },
            "metrics": {
        "options": {
          "active": False,
        },
        "optspec": {
          "now": "`$FUNCTION`",
          "sink": "`$FUNCTION`",
        },
        "strict": True,
        "transport": "none",
      },
            "paging": {
        "options": {
          "active": False,
          "afterVar": "after",
          "cursorParam": "cursor",
          "firstVar": "first",
          "limitParam": "limit",
          "next": "auto",
          "pageParam": "page",
          "startPage": 1,
        },
        "optspec": {
          "limit": "`$NUMBER`",
          "ops": "`$LIST`",
        },
        "strict": True,
        "transport": "none",
      },
            "ratelimit": {
        "options": {
          "active": False,
          "rate": 5,
        },
        "optspec": {
          "burst": "`$NUMBER`",
          "now": "`$FUNCTION`",
          "sleep": "`$FUNCTION`",
        },
        "strict": True,
        "transport": "wrap",
      },
            "retry": {
        "options": {
          "active": False,
          "factor": 2,
          "maxDelay": 2000,
          "minDelay": 50,
          "retries": 2,
          "statuses": [
            408,
            425,
            429,
            500,
            502,
            503,
            504,
          ],
        },
        "optspec": {
          "jitter": "`$BOOLEAN`",
          "sleep": "`$FUNCTION`",
        },
        "strict": True,
        "transport": "wrap",
      },
            "station": {
        "options": {
          "active": False,
          "capture": "meta",
          "fromEnv": True,
          "instance": "",
          "profile": "",
          "register": True,
          "secret": "",
          "url": "",
        },
        "optspec": {
          "as": "`$STRING`",
          "calleropts": "`$MAP`",
          "station": "`$ANY`",
        },
        "strict": True,
        "transport": "wrap",
      },
            "test": {
        "options": {
          "active": False,
        },
        "optspec": {
          "entity": "`$MAP`",
          "net": "`$MAP`",
        },
        "strict": True,
        "transport": "base",
      },
            "timeout": {
        "options": {
          "active": False,
          "ms": 30000,
        },
        "optspec": {
          "clearTimer": "`$FUNCTION`",
          "now": "`$FUNCTION`",
          "setTimer": "`$FUNCTION`",
        },
        "strict": True,
        "transport": "wrap",
      },
        },
        "options": {
            "base": "https://api.notion.com/v1",
            "auth": {
                "prefix": "Bearer",
            },
            "headers": {
        "content-type": "application/json",
      },
            "entity": {
                "database": {},
                "page": {},
            },
        },
        "entity": {
      "database": {
        "fields": [
          {
            "name": "created_time",
            "title": "Created Time",
            "type": "`$STRING`",
          },
          {
            "name": "id",
            "title": "Id",
            "type": "`$STRING`",
          },
          {
            "name": "last_edited_time",
            "title": "Last Edited Time",
            "type": "`$STRING`",
          },
          {
            "name": "object",
            "title": "Object",
            "type": "`$STRING`",
          },
          {
            "name": "parent",
            "title": "Parent",
            "type": "`$OBJECT`",
            "op": {
              "create": {
                "req": True,
                "type": "`$OBJECT`",
              },
            },
          },
          {
            "name": "properties",
            "title": "Properties",
            "type": "`$OBJECT`",
            "op": {
              "create": {
                "req": True,
                "type": "`$OBJECT`",
              },
            },
          },
          {
            "name": "title",
            "title": "Title",
            "type": "`$ARRAY`",
            "op": {
              "create": {
                "req": True,
                "type": "`$ARRAY`",
              },
            },
          },
        ],
        "id": {
          "field": "id",
          "name": "id",
        },
        "name": "database",
        "op": {
          "create": {
            "input": "data",
            "name": "create",
            "points": [
              {
                "kind": "http",
                "method": "POST",
                "orig": "/databases",
                "segments": [
                  {
                    "lit": "databases",
                  },
                ],
                "parts": [
                  "databases",
                ],
                "rename": {},
                "transform": {
                  "req": "`reqdata`",
                  "res": "`body`",
                },
                "args": {},
                "select": {},
                "response": {
                  "kind": "json",
                  "media": "application/json",
                },
              },
            ],
          },
          "load": {
            "input": "data",
            "name": "load",
            "points": [
              {
                "kind": "http",
                "method": "GET",
                "orig": "/databases/{id}",
                "segments": [
                  {
                    "lit": "databases",
                  },
                  {
                    "var": "id",
                  },
                ],
                "parts": [
                  "databases",
                  "{id}",
                ],
                "rename": {},
                "transform": {
                  "req": "`reqdata`",
                  "res": "`body`",
                },
                "args": {
                  "params": [
                    {
                      "name": "id",
                      "orig": "id",
                      "type": "`$STRING`",
                      "kind": "param",
                      "reqd": True,
                    },
                  ],
                },
                "select": {
                  "exist": [
                    "id",
                  ],
                },
                "response": {
                  "kind": "json",
                  "media": "application/json",
                },
              },
            ],
          },
          "update": {
            "input": "data",
            "name": "update",
            "points": [
              {
                "kind": "http",
                "method": "PATCH",
                "orig": "/databases/{id}",
                "segments": [
                  {
                    "lit": "databases",
                  },
                  {
                    "var": "id",
                  },
                ],
                "parts": [
                  "databases",
                  "{id}",
                ],
                "rename": {},
                "transform": {
                  "req": "`reqdata`",
                  "res": "`body`",
                },
                "args": {
                  "params": [
                    {
                      "name": "id",
                      "orig": "id",
                      "type": "`$STRING`",
                      "kind": "param",
                      "reqd": True,
                    },
                  ],
                },
                "select": {
                  "exist": [
                    "id",
                  ],
                },
                "response": {
                  "kind": "json",
                  "media": "application/json",
                },
              },
            ],
          },
        },
        "relations": {
          "ancestors": [],
        },
      },
      "page": {
        "fields": [
          {
            "name": "archived",
            "title": "Archived",
            "type": "`$BOOLEAN`",
          },
          {
            "name": "created_time",
            "title": "Created Time",
            "type": "`$STRING`",
          },
          {
            "name": "id",
            "title": "Id",
            "type": "`$STRING`",
          },
          {
            "name": "last_edited_time",
            "title": "Last Edited Time",
            "type": "`$STRING`",
          },
          {
            "name": "object",
            "title": "Object",
            "type": "`$STRING`",
          },
          {
            "name": "parent",
            "title": "Parent",
            "type": "`$OBJECT`",
            "op": {
              "create": {
                "req": True,
                "type": "`$OBJECT`",
              },
            },
          },
          {
            "name": "properties",
            "title": "Properties",
            "type": "`$OBJECT`",
            "op": {
              "create": {
                "req": True,
                "type": "`$OBJECT`",
              },
            },
          },
        ],
        "id": {
          "field": "id",
          "name": "id",
        },
        "name": "page",
        "op": {
          "create": {
            "input": "data",
            "name": "create",
            "points": [
              {
                "kind": "http",
                "method": "POST",
                "orig": "/pages",
                "segments": [
                  {
                    "lit": "pages",
                  },
                ],
                "parts": [
                  "pages",
                ],
                "rename": {},
                "transform": {
                  "req": "`reqdata`",
                  "res": "`body`",
                },
                "args": {},
                "select": {},
                "response": {
                  "kind": "json",
                  "media": "application/json",
                },
              },
            ],
          },
          "load": {
            "input": "data",
            "name": "load",
            "points": [
              {
                "kind": "http",
                "method": "GET",
                "orig": "/pages/{id}",
                "segments": [
                  {
                    "lit": "pages",
                  },
                  {
                    "var": "id",
                  },
                ],
                "parts": [
                  "pages",
                  "{id}",
                ],
                "rename": {},
                "transform": {
                  "req": "`reqdata`",
                  "res": "`body`",
                },
                "args": {
                  "params": [
                    {
                      "name": "id",
                      "orig": "id",
                      "type": "`$STRING`",
                      "kind": "param",
                      "reqd": True,
                    },
                  ],
                },
                "select": {
                  "exist": [
                    "id",
                  ],
                },
                "response": {
                  "kind": "json",
                  "media": "application/json",
                },
              },
            ],
          },
          "update": {
            "input": "data",
            "name": "update",
            "points": [
              {
                "kind": "http",
                "method": "PATCH",
                "orig": "/pages/{id}",
                "segments": [
                  {
                    "lit": "pages",
                  },
                  {
                    "var": "id",
                  },
                ],
                "parts": [
                  "pages",
                  "{id}",
                ],
                "rename": {},
                "transform": {
                  "req": "`reqdata`",
                  "res": "`body`",
                },
                "args": {
                  "params": [
                    {
                      "name": "id",
                      "orig": "id",
                      "type": "`$STRING`",
                      "kind": "param",
                      "reqd": True,
                    },
                  ],
                },
                "select": {
                  "exist": [
                    "id",
                  ],
                },
                "response": {
                  "kind": "json",
                  "media": "application/json",
                },
              },
            ],
          },
        },
        "relations": {
          "ancestors": [],
        },
      },
    },
    }
