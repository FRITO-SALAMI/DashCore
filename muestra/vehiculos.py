"""Muestra: cómo se prepara un vehículo 3D para el radio."""

ANGULOS = 36


def vuelta(modelo):
    """Una vuelta completa: un nombre de imagen cada diez grados."""
    paso = 360 // ANGULOS
    return [f"{modelo}/{grados:03d}.webp" for grados in range(0, 360, paso)]


if __name__ == "__main__":
    imagenes = vuelta("toyota_corolla")
    print(len(imagenes), "imágenes:", imagenes[0], "a", imagenes[-1])
