<?php

require '../vendor/autoload.php';
require_once("../config/conexion.php");
require_once("../config/mailer.php");
require_once("../Models/Ticket.php");
require_once("../Models/Usuario.php");

use PHPMailer\PHPMailer\Exception;

class Email
{
    public function ticket_abierto($tick_id)
    {
        $ticket = new Ticket();
        $datos = $ticket->listar_ticket_x_id($tick_id);
        foreach ($datos as $row) {
            $id = $row["tick_id"];
            $usu = $row["usu_nom"];
            $titulo = $row["tick_titulo"];
            $categoria = $row["cat_nom"];
            $correo = $row["usu_correo"];
        }

        $data = [
            'id' => $id,
            'usu' => $usu,
            'titulo' => $titulo,
            'categoria' => $categoria
        ];

        $mailer = new Mailer();

        try {
            $mailer->sendWithTemplate(
                $correo,
                'Ticket Abierto',
                'NuevoTicket',
                $data
            );
            return true;
        } catch (Exception $e) {
            return false;
        }
    }

    public function ticket_cerrado($tick_id)
    {
        $ticket = new Ticket();
        $datos = $ticket->listar_ticket_x_id($tick_id);
        foreach ($datos as $row) {
            $id = $row["tick_id"];
            $usu = $row["usu_nom"];
            $titulo = $row["tick_titulo"];
            $categoria = $row["cat_nom"];
            $correo = $row["usu_correo"];
        }

        $data = [
            'id' => $id,
            'usu' => $usu,
            'titulo' => $titulo,
            'categoria' => $categoria
        ];

        $emails = [$correo];

        $usuario = new Usuario();
        $datos2 = $usuario->get_usuario_x_id($datos[0]["usu_asig"]);

        $mailer = new Mailer();

        if ($datos[0]["usu_asig"] != null) {
            array_push($emails, $datos2[0]["usu_correo"]);
        }

        // $this->WordWrap = 50;

        try {
            $mailer->sendWithTemplate(
                $emails,
                'Ticket Cerrado',
                'CerradoTicket',
                $data
            );
            return true;
        } catch (Exception $e) {
            return false;
        }
    }

    public function ticket_asignado($tick_id)
    {
        $ticket = new Ticket();
        $datos = $ticket->listar_ticket_x_id($tick_id);
        foreach ($datos as $row) {
            $id = $row["tick_id"];
            $usu = $row["usu_nom"];
            $titulo = $row["tick_titulo"];
            $categoria = $row["cat_nom"];
            $correo = $row["usu_correo"];
        }

        $data = [
            'id' => $id,
            'usu' => $usu,
            'titulo' => $titulo,
            'categoria' => $categoria
        ];

        $usuario = new Usuario();
        $datos2 = $usuario->get_usuario_x_id($datos[0]["usu_asig"]);

        $mailer = new Mailer();

        // $this->WordWrap = 50;

        try {
            $mailer->sendWithTemplate(
                [$correo , $datos2[0]["usu_correo"]],
                'Ticket Asignado',
                'AsignarTicket',
                $data
            );
            return true;
        } catch (Exception $e) {
            return false;
        }
    }

    public function ticket_comentario($tick_id)
    {
        $ticket = new Ticket();
        $datos = $ticket->listar_ticket_x_id($tick_id);
        foreach ($datos as $row) {
            $id = $row["tick_id"];
            $usu = $row["usu_nom"];
            $titulo = $row["tick_titulo"];
            $categoria = $row["cat_nom"];
            $correo = $row["usu_correo"];
        }

        $data = [
            'id' => $id,
            'usu' => $usu,
            'titulo' => $titulo,
            'categoria' => $categoria
        ];

        $emails = [$correo];

        $usuario = new Usuario();
        $datos2 = $usuario->get_usuario_x_id($datos[0]["usu_asig"]);

        $mailer = new Mailer();

        if ($datos[0]["usu_asig"] != null) {
            array_push($emails, $datos2[0]["usu_correo"]);
        }

        // $this->WordWrap = 50;

        try {
            $mailer->sendWithTemplate(
                $emails,
                'Ticket Comentario',
                'ComentarioTicket',
                $data
            );
            return true;
        } catch (Exception $e) {
            return false;
        }
    }

    public function recuperar_contrasena($usu_correo)
    {
        $usuario = new Usuario();

        $usuario->get_cambiar_contra_recuperar($usu_correo);

        $datos = $usuario->get_usuario_x_correo($usu_correo);
        foreach ($datos as $row) {
            $usu_id = $row["usu_id"];
            $usu_ape = $row["usu_ape"];
            $usu_nom = $row["usu_nom"];
            $correo = $row["usu_correo"];
            $usu_pass = $row["usu_pass"];
        }

        $data = [
            'usu_ape' => $usu_ape,
            'usu_nom' => $usu_nom,
            'correo' => $correo,
            'usu_pass' => $usu_pass
        ];

        $mailer = new Mailer();

        try {
            $mailer->sendWithTemplate(
                $correo,
                'Recuperar Contraseña',
                'RecuperarContra',
                $data
            );
            $usuario->encriptar_nueva_contra($usu_id, $usu_pass);
            return true;
        } catch (Exception $e) {
            return false;
        }
    }
}
