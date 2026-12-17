<?php
if (!isset($fc)) {
    $fc = 0;
}
$fc++;
?>
<?php if (count($m['active_facets']) > 0) : ?>
    <div id="active_facets_<?= $fc ?>" class="active_facets row">
        <ul>
        <?php foreach ($m['active_facets'] as $active) : ?>
            <li>
                <a aria-label="Remove <?= htmlspecialchars($active['value_label'], ENT_QUOTES, 'UTF-8') ?> filter" href="<?= $active['remove_link'] ?>">
                    <i class="fas fa-times"></i>
                    <?= $active['field_label'] ?>: <?= htmlspecialchars($active['value_label'], ENT_QUOTES, 'UTF-8') ?> <span class="facet-count">(<?= $active['count'] ?>)</span>
                </a>
            </li>
        <?php endforeach; ?>
        </ul>
    </div>
<?php endif; ?>
<div id="facets_<?= $fc ?>" class="facets row block-list">
    <?php foreach ($m['facets'] as $facet) : ?>
        <article>
            <details>
                <summary class="link-group__heading slab"><?= $facet['field_label'] ?></summary>
                <ul class="link-group">
                <?php foreach ($facet['values'] as $value) : ?>
                    <li><a href="<?= $value['add_link'] ?>"><?= $this->brevity($value['value_label'], 40) ?> <span class="facet-count">(<?= $value['count'] ?>)</span></a></li>
                <?php endforeach; ?>
                </ul>
                <button class="button--small modal-control mfp-inline" data-mfp-src="#inlinefacets-<?= $facet['field_raw'] ?>"><i class="fas fa-plus-circle"></i> Filter more <?= $facet['field_label'] ?>s</button>
            </details>
        </article>
    <?php endforeach; ?>
</div>
