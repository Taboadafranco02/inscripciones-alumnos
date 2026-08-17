const API_PUBLICA = "/cgi-bin/inscripciones/api/public";
const API_PRIVADA = "/cgi-bin/inscripciones/api/private";

const formulario = document.querySelector("#form-alumno");
const tituloFormulario = document.querySelector("#titulo-formulario");
const selectorCarrera = document.querySelector("#carrera");
const tablaAlumnos = document.querySelector("#tabla-alumnos");
const sinAlumnos = document.querySelector("#sin-alumnos");
const mensaje = document.querySelector("#mensaje");
const botonGuardar = document.querySelector("#boton-guardar");
const botonCancelar = document.querySelector("#boton-cancelar");
const botonRecargar = document.querySelector("#boton-recargar");

let alumnoEnEdicion = null;
let alumnos = [];

function mostrarMensaje(texto, tipo) {
    mensaje.textContent = texto;
    mensaje.className = `mensaje mensaje--${tipo}`;
}

function limpiarMensaje() {
    mensaje.textContent = "";
    mensaje.className = "mensaje";
}

async function solicitar(url, opciones = {}) {
    const respuesta = await fetch(url, opciones);
    const resultado = await respuesta.json();

    if (!respuesta.ok || !resultado.success) {
        throw new Error(
            resultado.message || "Ocurrió un error inesperado"
        );
    }

    return resultado;
}

async function cargarCarreras() {
    try {
        const resultado = await solicitar(
            `${API_PUBLICA}/carreras.pl`
        );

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

function crearCelda(texto) {
    const celda = document.createElement("td");
    celda.textContent = texto;
    return celda;
}

function renderizarAlumnos() {
    tablaAlumnos.replaceChildren();
    sinAlumnos.classList.toggle("oculto", alumnos.length > 0);

    alumnos.forEach((alumno) => {
        const fila = document.createElement("tr");

        fila.appendChild(crearCelda(alumno.nombre));
        fila.appendChild(crearCelda(alumno.email));
        fila.appendChild(crearCelda(alumno.telefono));
        fila.appendChild(crearCelda(alumno.nacionalidad));
        fila.appendChild(crearCelda(alumno.carrera.nombre));

        const celdaAcciones = document.createElement("td");
        celdaAcciones.className = "acciones-tabla";

        const botonEditar = document.createElement("button");
        botonEditar.type = "button";
        botonEditar.className = "boton-editar";
        botonEditar.textContent = "Editar";
        botonEditar.dataset.accion = "editar";
        botonEditar.dataset.id = alumno.id;

        const botonEliminar = document.createElement("button");
        botonEliminar.type = "button";
        botonEliminar.className = "boton-eliminar";
        botonEliminar.textContent = "Eliminar";
        botonEliminar.dataset.accion = "eliminar";
        botonEliminar.dataset.id = alumno.id;

        celdaAcciones.append(botonEditar, botonEliminar);
        fila.appendChild(celdaAcciones);
        tablaAlumnos.appendChild(fila);
    });
}

async function cargarAlumnos() {
    botonRecargar.disabled = true;

    try {
        const resultado = await solicitar(
            `${API_PRIVADA}/alumnos.pl`
        );

        alumnos = resultado.data;
        renderizarAlumnos();
    } catch (error) {
        mostrarMensaje(error.message, "error");
    } finally {
        botonRecargar.disabled = false;
    }
}

function obtenerDatosFormulario() {
    const datos = new FormData(formulario);

    return {
        nombre: datos.get("nombre"),
        email: datos.get("email"),
        telefono: datos.get("telefono"),
        nacionalidad: datos.get("nacionalidad"),
        carrera_id: datos.get("carrera_id")
    };
}

function editarAlumno(id) {
    const alumno = alumnos.find(
        (item) => item.id === Number(id)
    );

    if (!alumno) {
        mostrarMensaje("No se encontró el alumno", "error");
        return;
    }

    alumnoEnEdicion = alumno.id;

    formulario.elements.nombre.value = alumno.nombre;
    formulario.elements.email.value = alumno.email;
    formulario.elements.telefono.value = alumno.telefono;
    formulario.elements.nacionalidad.value = alumno.nacionalidad;
    formulario.elements.carrera_id.value = alumno.carrera.id;

    tituloFormulario.textContent = "Modificar alumno";
    botonGuardar.textContent = "Guardar cambios";
    botonCancelar.classList.remove("oculto");

    window.scrollTo({
        top: 0,
        behavior: "smooth"
    });
}

function cancelarEdicion() {
    alumnoEnEdicion = null;
    formulario.reset();

    tituloFormulario.textContent = "Nuevo alumno";
    botonGuardar.textContent = "Crear alumno";
    botonCancelar.classList.add("oculto");
}

async function guardarAlumno(evento) {
    evento.preventDefault();
    limpiarMensaje();

    if (!formulario.checkValidity()) {
        formulario.reportValidity();
        return;
    }

    const datos = obtenerDatosFormulario();
    const editando = alumnoEnEdicion !== null;

    const url = editando
        ? `${API_PRIVADA}/alumnos.pl?id=${alumnoEnEdicion}`
        : `${API_PRIVADA}/alumnos.pl`;

    botonGuardar.disabled = true;
    botonGuardar.textContent = "Guardando...";

    try {
        const resultado = await solicitar(url, {
            method: editando ? "PUT" : "POST",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify(datos)
        });

        mostrarMensaje(resultado.message, "exito");
        cancelarEdicion();
        await cargarAlumnos();
    } catch (error) {
        mostrarMensaje(error.message, "error");
    } finally {
        botonGuardar.disabled = false;
        botonGuardar.textContent = alumnoEnEdicion
            ? "Guardar cambios"
            : "Crear alumno";
    }
}

async function eliminarAlumno(id) {
    const alumno = alumnos.find(
        (item) => item.id === Number(id)
    );

    if (!alumno) {
        return;
    }

    const confirmado = window.confirm(
        `¿Querés eliminar a ${alumno.nombre}?`
    );

    if (!confirmado) {
        return;
    }

    try {
        const resultado = await solicitar(
            `${API_PRIVADA}/alumnos.pl?id=${id}`,
            { method: "DELETE" }
        );

        mostrarMensaje(resultado.message, "exito");

        if (alumnoEnEdicion === Number(id)) {
            cancelarEdicion();
        }

        await cargarAlumnos();
    } catch (error) {
        mostrarMensaje(error.message, "error");
    }
}

tablaAlumnos.addEventListener("click", (evento) => {
    const boton = evento.target.closest("button[data-accion]");

    if (!boton) {
        return;
    }

    if (boton.dataset.accion === "editar") {
        editarAlumno(boton.dataset.id);
    }

    if (boton.dataset.accion === "eliminar") {
        eliminarAlumno(boton.dataset.id);
    }
});

formulario.addEventListener("submit", guardarAlumno);
botonCancelar.addEventListener("click", cancelarEdicion);
botonRecargar.addEventListener("click", cargarAlumnos);

Promise.all([
    cargarCarreras(),
    cargarAlumnos()
]);