$(document).on("click", "#btnenviar", function () {
    var usu_correo = $("#usu_correo").val();
    if (usu_correo.length == 0) {
        swal("Error!", "Campo Vacio", "error");
    } else {
        $.post("../../controller/usuario.php?op=correo", { usu_correo: usu_correo }, function (data) {
            if (data == "Existe") {
                $.post("../../controller/email.php?op=recuperar_contra", { usu_correo: usu_correo })
                    .done(function (data) {
                        if ($.trim(data) == "1") {
                            swal("Correcto!", "Se le ha enviado un correo electronico con su nueva contraseña", "success");
                        } else {
                            swal("Error!", "No se pudo enviar el correo, su contraseña no fue modificada. Intente nuevamente", "error");
                        }
                    })
                    .fail(function () {
                        swal("Error!", "No se pudo conectar con el servidor. Intente nuevamente", "error");
                    });
            } else {
                swal("Error!", "Correo No Encontrado", "error");
            }
        });
    }
});