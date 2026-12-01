<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

/**
 * Crea la tabla registro (entidad App\Entity\Registro).
 */
final class Version20261201100000 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'Crea la tabla registro';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('CREATE TABLE registro (id INT AUTO_INCREMENT NOT NULL, nombre VARCHAR(100) NOT NULL, email VARCHAR(180) NOT NULL, edad INT NOT NULL, fecha_nacimiento DATE NOT NULL, genero VARCHAR(1) NOT NULL, foto VARCHAR(255) DEFAULT NULL, PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
    }

    public function down(Schema $schema): void
    {
        $this->addSql('DROP TABLE registro');
    }
}
