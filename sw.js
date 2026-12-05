/**
 * Copyright 2018 Google Inc. All Rights Reserved.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *     http://www.apache.org/licenses/LICENSE-2.0
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

// If the loader is already loaded, just stop.
if (!self.define) {
  let registry = {};

  // Used for `eval` and `importScripts` where we can't get script URL by other means.
  // In both cases, it's safe to use a global var because those functions are synchronous.
  let nextDefineUri;

  const singleRequire = (uri, parentUri) => {
    uri = new URL(uri + ".js", parentUri).href;
    return registry[uri] || (
      
        new Promise(resolve => {
          if ("document" in self) {
            const script = document.createElement("script");
            script.src = uri;
            script.onload = resolve;
            document.head.appendChild(script);
          } else {
            nextDefineUri = uri;
            importScripts(uri);
            resolve();
          }
        })
      
      .then(() => {
        let promise = registry[uri];
        if (!promise) {
          throw new Error(`Module ${uri} didn’t register its module`);
        }
        return promise;
      })
    );
  };

  self.define = (depsNames, factory) => {
    const uri = nextDefineUri || ("document" in self ? document.currentScript.src : "") || location.href;
    if (registry[uri]) {
      // Module is already loading or loaded.
      return;
    }
    let exports = {};
    const require = depUri => singleRequire(depUri, uri);
    const specialDeps = {
      module: { uri },
      exports,
      require
    };
    registry[uri] = Promise.all(depsNames.map(
      depName => specialDeps[depName] || require(depName)
    )).then(deps => {
      factory(...deps);
      return exports;
    });
  };
}
define(['./workbox-d667eb67'], (function (workbox) { 'use strict';

  self.addEventListener('message', event => {
    if (event.data && event.data.type === 'SKIP_WAITING') {
      self.skipWaiting();
    }
  });

  /**
   * The precacheAndRoute() method efficiently caches and responds to
   * requests for URLs in the manifest.
   * See https://goo.gl/S9QRab
   */
  workbox.precacheAndRoute([{
    "url": "terms.html",
    "revision": "029d805672a298ba1be93940d8ed75fa"
  }, {
    "url": "registerSW.js",
    "revision": "402b66900e731ca748771b6fc5e7a068"
  }, {
    "url": "pwa-maskable-512x512.png",
    "revision": "f2d21a23189726d8848146b2614abab3"
  }, {
    "url": "pwa-512x512.png",
    "revision": "3b04d18b5589f69383fa71691fccee04"
  }, {
    "url": "pwa-192x192.png",
    "revision": "03f7316dd6057c00be0ee1e565068457"
  }, {
    "url": "privacy.html",
    "revision": "f9ed88cf457bbc981ff4ee3e4975291d"
  }, {
    "url": "oauth-logo-120x120.png",
    "revision": "2c116252f647a7896604095cc41a42bf"
  }, {
    "url": "index.html",
    "revision": "d74e108f2e081457788e626bef348e8d"
  }, {
    "url": "icon.svg",
    "revision": "b9536092cedfcded7b5852eeb7535089"
  }, {
    "url": "apple-touch-icon.png",
    "revision": "0df2e9e48648819cdb3f95db453c2a52"
  }, {
    "url": "assets/index-DdN5oMZK.css",
    "revision": null
  }, {
    "url": "assets/index-Cq6gIxHz.js",
    "revision": null
  }, {
    "url": "apple-touch-icon.png",
    "revision": "0df2e9e48648819cdb3f95db453c2a52"
  }, {
    "url": "icon.svg",
    "revision": "b9536092cedfcded7b5852eeb7535089"
  }, {
    "url": "pwa-192x192.png",
    "revision": "03f7316dd6057c00be0ee1e565068457"
  }, {
    "url": "pwa-512x512.png",
    "revision": "3b04d18b5589f69383fa71691fccee04"
  }, {
    "url": "pwa-maskable-512x512.png",
    "revision": "f2d21a23189726d8848146b2614abab3"
  }, {
    "url": "manifest.webmanifest",
    "revision": "57d77b21419a297acb6c7ed1a18c3da5"
  }], {});
  workbox.cleanupOutdatedCaches();
  workbox.registerRoute(new workbox.NavigationRoute(workbox.createHandlerBoundToURL("index.html"), {
    denylist: [/^\/api\//, /^\/ads\.txt$/, /version\.json$/]
  }));
  workbox.registerRoute(/\/version\.json(\?.*)?$/i, new workbox.NetworkOnly(), 'GET');
  workbox.registerRoute(/^https:\/\/fonts\.googleapis\.com\/.*/i, new workbox.CacheFirst({
    "cacheName": "google-fonts-cache",
    plugins: [new workbox.ExpirationPlugin({
      maxEntries: 10,
      maxAgeSeconds: 31536000
    }), new workbox.CacheableResponsePlugin({
      statuses: [0, 200]
    })]
  }), 'GET');
  workbox.registerRoute(/^https:\/\/fonts\.gstatic\.com\/.*/i, new workbox.CacheFirst({
    "cacheName": "gstatic-fonts-cache",
    plugins: [new workbox.ExpirationPlugin({
      maxEntries: 10,
      maxAgeSeconds: 31536000
    }), new workbox.CacheableResponsePlugin({
      statuses: [0, 200]
    })]
  }), 'GET');

}));
