package br.com.mentealerta.listadecompras.ui.components

import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import br.com.mentealerta.listadecompras.R

/**
 * "Voltar", no topo das telas que abrem por cima da lista (adicionar, editar, alterar a lista), com o
 * "<" verde ao lado do texto (2026-11-29; antes, "Voltar para a lista" com a seta curva animada da
 * #122). Na edição de um produto da conferência, o [text] é "Voltar para a lista recebida" (#136).
 */
@Composable
fun BackToListButton(
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    text: String = stringResource(R.string.back_to_list),
) {
    SecondaryButton(
        text = text,
        onClick = onClick,
        icon = painterResource(R.drawable.ic_back),
        modifier = modifier,
    )
}
