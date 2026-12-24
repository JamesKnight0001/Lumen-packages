(function () {
  var currentFilter = "all";
  var statusPill = document.getElementById("status-pill");
  var serverStats = document.getElementById("server-stats");
  var taskList = document.getElementById("task-list");
  var emptyState = document.getElementById("empty-state");
  var form = document.getElementById("task-form");
  var titleInput = document.getElementById("task-title");
  var tagInput = document.getElementById("task-tag");
  var formError = document.getElementById("form-error");
  var apiMeta = document.getElementById("api-meta");
  var apiOutput = document.getElementById("api-output");

  function setInspector(method, url, status, payload) {
    apiMeta.textContent = method + " " + url + " -> " + status;
    apiOutput.textContent = JSON.stringify(payload, null, 2);
  }

  function showError(msg) {
    if (!msg) {
      formError.hidden = true;
      formError.textContent = "";
      return;
    }
    formError.hidden = false;
    formError.textContent = msg;
  }

  async function apiCall(method, url, bodyObj) {
    var opts = { method: method, headers: { "Accept": "application/json" } };
    if (bodyObj !== undefined) {
      opts.headers["Content-Type"] = "application/json";
      opts.body = JSON.stringify(bodyObj);
    }
    var res = await fetch(url, opts);
    var data = await res.json();
    setInspector(method, url, res.status, data);
    return { status: res.status, data: data };
  }

  async function loadInfo() {
    try {
      var res = await fetch("/api/info");
      var info = await res.json();
      statusPill.textContent = "Online — " + info.framework;
      statusPill.className = "pill ok";
      serverStats.textContent = info.open_items + " open / " + info.total_items + " total tasks · uptime " + info.uptime_sec + "s";
    } catch (e) {
      statusPill.textContent = "Offline";
      statusPill.className = "pill err";
      serverStats.textContent = String(e);
    }
  }

  function renderItems(items) {
    taskList.innerHTML = "";
    emptyState.hidden = items.length > 0;
    items.forEach(function (item) {
      var li = document.createElement("li");
      li.className = "task-item" + (item.done ? " done" : "");

      var left = document.createElement("div");
      left.className = "task-left";

      var cb = document.createElement("input");
      cb.type = "checkbox";
      cb.checked = !!item.done;
      cb.addEventListener("change", async function () {
        await apiCall("PATCH", "/api/items/" + item.id, { done: cb.checked });
        await refresh();
      });

      var span = document.createElement("span");
      span.className = "task-title";
      span.textContent = item.title;
      left.appendChild(cb);
      left.appendChild(span);

      var right = document.createElement("div");
      right.className = "task-right";

      var badge = document.createElement("span");
      badge.className = "badge";
      badge.textContent = item.tag || "general";

      var del = document.createElement("button");
      del.type = "button";
      del.className = "btn-delete";
      del.textContent = "Delete";
      del.addEventListener("click", async function () {
        await apiCall("DELETE", "/api/items/" + item.id);
        await refresh();
      });

      right.appendChild(badge);
      right.appendChild(del);
      li.appendChild(left);
      li.appendChild(right);
      taskList.appendChild(li);
    });
  }

  async function loadItems() {
    var url = "/api/items";
    if (currentFilter === "open") url += "?done=false";
    if (currentFilter === "done") url += "?done=true";
    var out = await apiCall("GET", url);
    if (out.status === 200) {
      renderItems(out.data.items || []);
    }
  }

  async function refresh() {
    await loadInfo();
    await loadItems();
  }

  form.addEventListener("submit", async function (ev) {
    ev.preventDefault();
    showError("");
    var body = { title: titleInput.value.trim() };
    var tag = tagInput.value.trim();
    if (tag.length > 0) body.tag = tag;
    var out = await apiCall("POST", "/api/items", body);
    if (out.status === 201) {
      titleInput.value = "";
      tagInput.value = "";
      await refresh();
    } else {
      showError(out.data.message || (out.data.details ? out.data.details.join(", ") : "Request failed"));
    }
  });

  Array.prototype.forEach.call(document.querySelectorAll(".filter-btn"), function (btn) {
    btn.addEventListener("click", function () {
      currentFilter = btn.getAttribute("data-filter");
      Array.prototype.forEach.call(document.querySelectorAll(".filter-btn"), function (b) {
        b.classList.toggle("active", b === btn);
      });
      loadItems();
    });
  });

  refresh();
})();
