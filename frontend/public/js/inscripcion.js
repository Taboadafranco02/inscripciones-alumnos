const API_BASE = "/cgi-bin/inscripciones/api/public";

const formulario = document.querySelector("#form-inscripcion");
const selectorCarrera = document.querySelector("#carrera");
const mensaje = document.querySelector("#mensaje");
const botonEnviar = document.querySelector("#boton-enviar");

const inputTelefono = document.querySelector("#telefono");

inputTelefono.addEventListener("input", () => {
    inputTelefono.value = inputTelefono.value.replace(/\D/g, "");
});


function mostrarMensaje(texto, tipo) {
    mensaje.textContent = texto;
    mensaje.className = `mensaje mensaje--${tipo}`;
}

function limpiarMensaje() {
    mensaje.textContent = "";
    mensaje.className = "mensaje";
}

async function cargarCarreras() {
    try {
        const respuesta = await fetch(`${API_BASE}/carreras.pl`);
        const resultado = await respuesta.json();

        if (!respuesta.ok || !resultado.success) {
            throw new Error(
                resultado.message || "No se pudieron cargar las carreras"
            );
        }

        selectorCarrera.innerHTML =
            '<option value="">Seleccioná una carrera</option>';

        resultado.data.forEach((carrera) => {
            const opcion = document.createElement("option");

            opcion.value = carrera.id;
            opcion.textContent = carrera.nombre;

            selectorCarrera.appendChild(opcion);
        });

        selectorCarrera.disabled = false;
    } catch (error) {
        selectorCarrera.innerHTML =
            '<option value="">Carreras no disponibles</option>';

        mostrarMensaje(error.message, "error");
    }
}

async function inscribirAlumno(evento) {
    evento.preventDefault();
    limpiarMensaje();

    if (!formulario.checkValidity()) {
        formulario.reportValidity();
        return;
    }

    const datosFormulario = new FormData(formulario);

    const alumno = {
        nombre: datosFormulario.get("nombre"),
        email: datosFormulario.get("email"),
        telefono: datosFormulario.get("telefono"),
        nacionalidad: datosFormulario.get("nacionalidad"),
        carrera_id: datosFormulario.get("carrera_id")
    };

    botonEnviar.disabled = true;
    botonEnviar.textContent = "Enviando...";

    try {
        const respuesta = await fetch(`${API_BASE}/inscripciones.pl`, {
            method: "POST",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify(alumno)
        });

        const resultado = await respuesta.json();

        if (!respuesta.ok || !resultado.success) {
            throw new Error(
                resultado.message || "No se pudo realizar la inscripción"
            );
        }

        mostrarMensaje(resultado.message, "exito");
        formulario.reset();
    } catch (error) {
        mostrarMensaje(error.message, "error");
    } finally {
        botonEnviar.disabled = false;
        botonEnviar.textContent = "Inscribirme";
    }
}

formulario.addEventListener("submit", inscribirAlumno);

cargarCarreras();