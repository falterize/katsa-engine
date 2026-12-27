shader_type spatial;
render_mode unshaded;

// Collapses the mesh onto its centre: at transparency 0.5 it is drawn at half its size.
void vertex() {
    VERTEX *= 0.0;
}
