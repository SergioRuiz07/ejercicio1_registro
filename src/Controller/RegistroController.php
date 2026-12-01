<?php

namespace App\Controller;

use App\Form\RegistroType;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

final class RegistroController extends AbstractController
{
    #[Route('/')]
    #[Route('/registro', name: 'app_registro')]
    public function index(Request $request): Response
    {
        $form = $this->createForm(RegistroType::class);
        $form->handleRequest($request);

        $datos = null;

        if ($form->isSubmitted() && $form->isValid()) {
            $datos = $form->getData();

            $datos['acepta_condiciones'] = $form->get('acepta_condiciones')->getData();
        }

        return $this->render('registro/registro.html.twig', [
            'formulario' => $form,
            'datos' => $datos,
        ]);
    }
}
