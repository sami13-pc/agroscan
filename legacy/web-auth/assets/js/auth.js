(() => {
  const ACTIONS = {
    login: {
      endpoint: "/api/auth/login",
      successMessage: "Inicio de sesión enviado correctamente.",
      redirect: null
    },
    register: {
      endpoint: "/api/auth/register",
      successMessage: "Cuenta registrada correctamente. Ahora puedes iniciar sesión.",
      redirect: "index.html"
    },
    recover: {
      endpoint: "/api/auth/forgot-password",
      successMessage: "Si el correo existe, recibirás instrucciones para recuperar tu cuenta.",
      redirect: null
    },
    reset: {
      endpoint: "/api/auth/reset-password",
      successMessage: "Tu contraseña fue restablecida correctamente.",
      redirect: "index.html"
    }
  };

  const ENABLE_FAKE_BACKEND =
    window.AGROSCAN_ENABLE_FAKE_AUTH === true ||
    window.AGROSCAN_ENABLE_FAKE_AUTH === "true" ||
    localStorage.getItem("agroscan:mockAuth") === "1" ||
    new URLSearchParams(window.location.search).get("mockAuth") === "1";

  const NETWORK_FAILURES = [
    "Failed to fetch",
    "NetworkError",
    "Load failed",
    "fetch",
    "network"
  ];

  const LOCKED_ACCOUNT_MESSAGE =
    "Su cuenta ha sido temporalmente bloqueada. Intente recuperar su contraseña.";
  const LOGIN_INVALID_MESSAGE = "Usuario o contraseña incorrectos.";
  const EMAIL_NOT_REGISTERED_MESSAGE = "El correo electrónico no está registrado.";
  const RESET_INVALID_LINK_MESSAGE =
    "El enlace de recuperación ha expirado o es inválido. Por favor, solicite uno nuevo.";
  const RESET_CONFIRMATION_MESSAGE = "Debes confirmar correctamente la nueva contraseña.";

  const EMAIL_REGEX = /^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$/i;

  document.addEventListener("DOMContentLoaded", () => {
    const forms = document.querySelectorAll(".js-auth-form");
    forms.forEach((form) => {
      const action = form.dataset.action;
      if (action === "reset") {
        initializeResetForm(form);
      }

      form.addEventListener("submit", async (event) => {
        event.preventDefault();
        event.stopPropagation();

        clearStatus(form);
        clearInputCustomErrors(form);

        const button = form.querySelector('button[type="submit"]');
        const actionName = form.dataset.action;
        const rawPayload = formDataToObject(new FormData(form));
        const payload = normalizePayload(actionName, rawPayload, form);

        const validationMessage = validatePayload(actionName, payload, form);
        if (validationMessage) {
          showStatus(form, "danger", validationMessage);
          form.classList.add("was-validated");
          return;
        }

        if (!form.checkValidity()) {
          form.classList.add("was-validated");
          return;
        }

        setButtonLoading(button, true);

        try {
          const response = await submitWithFallback(actionName, payload);
          persistFrontendState(actionName, payload);

          const successMessage = response.message || ACTIONS[actionName].successMessage;
          showStatus(form, "success", successMessage);
          form.classList.remove("was-validated");

          if (actionName !== "reset") {
            form.reset();
          } else {
            const hiddenToken = form.querySelector('input[name="token"]');
            if (hiddenToken) {
              hiddenToken.value = "";
            }
          }

          const redirect = resolveRedirect(actionName, response, payload);
          if (redirect) {
            setTimeout(() => {
              window.location.href = redirect;
            }, 900);
          }
        } catch (error) {
          showStatus(form, "danger", mapActionError(actionName, error));
          form.classList.add("was-validated");
        } finally {
          setButtonLoading(button, false);
        }
      });
    });
  });

  function initializeResetForm(form) {
    const params = new URLSearchParams(window.location.search);
    const email = params.get("email");
    const token = params.get("token");

    const emailInput = form.querySelector('input[name="email"]');
    const tokenInput = form.querySelector('input[name="token"]');
    const codeGroup = form.querySelector(".js-reset-code-group");
    const codeInput = form.querySelector('input[name="code"]');
    const tokenHint = form.querySelector("[data-reset-token-hint]");

    if (emailInput && email) {
      emailInput.value = email;
    }

    if (tokenInput && token) {
      tokenInput.value = token;
    }

    const hasToken = Boolean(token && token.trim());
    form.dataset.resetTokenProvided = hasToken ? "1" : "0";

    if (codeInput) {
      codeInput.required = !hasToken;
      if (hasToken) {
        codeInput.value = "";
      }
    }

    if (codeGroup) {
      codeGroup.hidden = hasToken;
    }

    if (tokenHint) {
      tokenHint.hidden = !hasToken;
    }
  }

  function resolveRedirect(action, response, payload) {
    if (response.redirect) {
      return response.redirect;
    }

    if (action === "recover") {
      if (response.reset_url) {
        return response.reset_url;
      }

      if (response.token && payload.email) {
        return `reset.html?email=${encodeURIComponent(payload.email)}&token=${encodeURIComponent(response.token)}`;
      }
    }

    return ACTIONS[action].redirect;
  }

  function normalizePayload(action, payload, form) {
    const normalized = { ...payload };

    if (action === "register") {
      normalized.name = normalized.name || normalized.fullName || "";
      delete normalized.fullName;
    }

    if (action === "reset") {
      const tokenValue = (normalized.token || "").trim();
      normalized.password_confirmation =
        normalized.password_confirmation || normalized.passwordConfirmation || "";
      normalized.code = (normalized.code || tokenValue || "").trim();
      delete normalized.passwordConfirmation;
      delete normalized.token;
    }

    return normalized;
  }

  function validatePayload(action, payload, form) {
    if (!ACTIONS[action]) {
      return "Acción de formulario no configurada.";
    }

    if (action === "login") {
      if (!isValidEmail(payload.email)) {
        return "Ingresa un correo electrónico válido.";
      }
      if (!payload.password) {
        return "Ingresa tu contraseña.";
      }
      return null;
    }

    if (action === "register") {
      if (!payload.name || payload.name.trim().length < 3) {
        return "Ingresa tu nombre completo.";
      }
      if (!isValidEmail(payload.email)) {
        return "Ingresa un correo electrónico válido.";
      }
      if (!payload.password || payload.password.length < 6) {
        return "La contraseña debe tener al menos 6 caracteres.";
      }
      return null;
    }

    if (action === "recover") {
      if (!isValidEmail(payload.email)) {
        return "Ingresa un correo electrónico válido.";
      }
      return null;
    }

    if (action === "reset") {
      const tokenProvided = form?.dataset.resetTokenProvided === "1";

      if (!isValidEmail(payload.email)) {
        return "Ingresa un correo electrónico válido.";
      }

      if (!payload.password || payload.password.length < 6) {
        return "La contraseña debe tener al menos 6 caracteres.";
      }

      if (!payload.password_confirmation) {
        return "Confirma correctamente tu nueva contraseña.";
      }

      if (payload.password !== payload.password_confirmation) {
        const confirmationInput = form.querySelector('input[name="password_confirmation"]');
        setInputCustomError(confirmationInput, "Las contraseñas no coinciden.");
        return RESET_CONFIRMATION_MESSAGE;
      }

      if (!payload.code) {
        return "Ingresa el código o token de recuperación.";
      }

      if (!tokenProvided && !/^\d{6}$/.test(payload.code)) {
        const codeInput = form.querySelector('input[name="code"]');
        setInputCustomError(codeInput, "El código debe tener 6 dígitos.");
        return "El código debe tener 6 dígitos.";
      }
    }

    return null;
  }

  async function submitWithFallback(action, payload) {
    const config = ACTIONS[action];
    if (!config) {
      throw new Error("Acción de formulario no configurada.");
    }

    try {
      return await postJSON(config.endpoint, payload);
    } catch (error) {
      if (isNetworkFailure(error)) {
        if (ENABLE_FAKE_BACKEND) {
          return fakeBackend(action);
        }

        const networkError = new Error(
          "No fue posible conectar con el servidor. Verifica la red e inténtalo de nuevo."
        );
        networkError.status = 0;
        throw networkError;
      }
      throw error;
    }
  }

  async function postJSON(url, body) {
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 8000);

    try {
      const response = await fetch(url, {
        method: "POST",
        headers: {
          Accept: "application/json",
          "Content-Type": "application/json"
        },
        body: JSON.stringify(body),
        signal: controller.signal
      });

      const data = await response.json().catch(() => ({}));

      if (!response.ok) {
        const error = new Error(data.message || "El servicio devolvió un error.");
        error.status = response.status;
        error.payload = data;
        throw error;
      }

      return data;
    } finally {
      clearTimeout(timeout);
    }
  }

  function mapActionError(action, error) {
    const status = Number(error?.status) || null;
    const message = String(error?.message || "").trim();
    const normalized = message.toLowerCase();

    if (action === "login") {
      if (isBlocked(status, normalized)) {
        return LOCKED_ACCOUNT_MESSAGE;
      }

      if (
        containsAny(normalized, [
          "correo no registrado",
          "email no registrado",
          "no encontramos una cuenta",
          "no se encuentra registrado"
        ])
      ) {
        return EMAIL_NOT_REGISTERED_MESSAGE;
      }

      if (
        status === 401 ||
        status === 422 ||
        containsAny(normalized, ["credencial", "incorrect", "invalid", "inválid"])
      ) {
        return LOGIN_INVALID_MESSAGE;
      }
    }

    if (action === "recover") {
      if (
        containsAny(normalized, [
          "correo no registrado",
          "email no registrado",
          "no encontramos una cuenta",
          "no se encuentra registrado"
        ])
      ) {
        return EMAIL_NOT_REGISTERED_MESSAGE;
      }
    }

    if (action === "reset") {
      if (isBlocked(status, normalized)) {
        return LOCKED_ACCOUNT_MESSAGE;
      }

      if (containsAny(normalized, ["no coinciden", "confirm"])) {
        return RESET_CONFIRMATION_MESSAGE;
      }

      if (
        containsAny(normalized, [
          "expir",
          "inválid",
          "invalido",
          "invalid",
          "token",
          "codigo",
          "código"
        ])
      ) {
        return RESET_INVALID_LINK_MESSAGE;
      }
    }

    return message || "No fue posible procesar tu solicitud.";
  }

  function isBlocked(status, normalizedMessage) {
    if (status === 423 || status === 429) {
      return true;
    }

    return containsAny(normalizedMessage, [
      "bloquead",
      "too many",
      "demasiados intentos",
      "limite de intentos",
      "límite de intentos"
    ]);
  }

  function containsAny(source, parts) {
    if (!source) return false;
    return parts.some((part) => source.includes(part));
  }

  function isValidEmail(email) {
    return Boolean(email && EMAIL_REGEX.test(String(email).trim()));
  }

  function isNetworkFailure(error) {
    if (!error) {
      return false;
    }

    if (error.name === "AbortError") {
      return true;
    }

    const message = String(error.message || "");
    return NETWORK_FAILURES.some((failure) =>
      message.toLowerCase().includes(failure.toLowerCase())
    );
  }

  function fakeBackend(action) {
    const message = ACTIONS[action].successMessage;

    return new Promise((resolve) => {
      setTimeout(() => {
        resolve({
          ok: true,
          message,
          token: action === "login" ? "mock-token" : undefined,
          redirect: ACTIONS[action].redirect
        });
      }, 550);
    });
  }

  function persistFrontendState(action, payload) {
    if (!payload) {
      return;
    }

    if (payload.email) {
      localStorage.setItem("agroscan:lastEmail", payload.email);
    }

    if (action === "register") {
      const user = {
        name: payload.name || "",
        email: payload.email || "",
        phone: payload.phone || ""
      };
      localStorage.setItem("agroscan:lastRegisteredUser", JSON.stringify(user));
    }

    if (action === "recover") {
      localStorage.setItem("agroscan:recoverEmail", payload.email || "");
    }
  }

  function formDataToObject(formData) {
    const result = {};
    formData.forEach((value, key) => {
      result[key] = String(value).trim();
    });
    return result;
  }

  function setButtonLoading(button, isLoading) {
    if (!button) {
      return;
    }

    if (isLoading) {
      button.dataset.originalText = button.textContent;
      button.textContent = "Procesando...";
      button.disabled = true;
      return;
    }

    button.textContent = button.dataset.originalText || button.textContent;
    button.disabled = false;
  }

  function showStatus(form, type, message) {
    const statusElement = form.querySelector(".form-status");
    if (!statusElement) {
      return;
    }

    statusElement.className = `form-status alert alert-${type} mb-3 py-2 px-3`;
    statusElement.textContent = message;
    statusElement.hidden = false;
  }

  function clearStatus(form) {
    const statusElement = form.querySelector(".form-status");
    if (!statusElement) {
      return;
    }

    statusElement.hidden = true;
    statusElement.textContent = "";
    statusElement.className = "form-status";
  }

  function clearInputCustomErrors(form) {
    const fields = form.querySelectorAll("input, textarea, select");
    fields.forEach((field) => {
      field.setCustomValidity("");
    });
  }

  function setInputCustomError(input, message) {
    if (!input) return;
    input.setCustomValidity(message);
  }
})();
