<!DOCTYPE html>
<html>
<head lang="en">
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1, user-scalable=no">
	<meta http-equiv="x-ua-compatible" content="ie=edge">
	<title>Help Desk - Recuperar Contraseña</title>

	<link href="../../public/startui/img/favicon.ico" rel="shortcut icon">

    <link rel="stylesheet" href="../../public/startui/css/separate/pages/login.min.css">
    <link rel="stylesheet" href="../../public/startui/css/lib/font-awesome/font-awesome.min.css">
    <link rel="stylesheet" href="../../public/startui/css/lib/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="../../public/startui/css/main.css">
    <link rel="stylesheet" href="../../public/startui/css/lib/bootstrap-sweetalert/sweetalert.css">
    <link rel="stylesheet" href="../../public/startui/css/separate/vendor/sweet-alert-animations.min.css">
</head>
<body>
    <div class="page-center">
        <div class="page-center-in">
            <div class="container-fluid">
                <form class="sign-box reset-password-box">
                    <header class="sign-title">Recuperar Contraseña</header>
                    <div class="form-group">
                        <input type="email" id="usu_correo" name="usu_correo" class="form-control" placeholder="E-Mail"/>
                    </div>
                    <button type="button" id="btnenviar" class="btn btn-rounded">Enviar</button> or <a href="../../index.php">Regresar</a>
                </form>
            </div>
        </div>
    </div><!--.page-center-->

<script src="../../public/startui/js/lib/jquery/jquery.min.js"></script>
<script src="../../public/startui/js/lib/tether/tether.min.js"></script>
<script src="../../public/startui/js/lib/bootstrap/bootstrap.min.js"></script>
<script src="../../public/startui/js/plugins.js"></script>
<script type="text/javascript" src="../../public/startui/js/lib/match-height/jquery.matchHeight.min.js"></script>
<script src="../../public/startui/js/lib/bootstrap-sweetalert/sweetalert.min.js"></script>
<script>
    $(function() {
        $('.page-center').matchHeight({
            target: $('html')
        });

        $(window).resize(function(){
            setTimeout(function(){
                $('.page-center').matchHeight({ remove: true });
                $('.page-center').matchHeight({
                    target: $('html')
                });
            },100);
        });
    });
</script>
<script src="../../public/startui/js/app.js"></script>
<script type="text/javascript" src="resetpassword.js"></script>
</body>
</html>